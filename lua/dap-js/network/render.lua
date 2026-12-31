local M = {}

local api = vim.api

local tick = 0

---@class dapjs.Canvas
---@field contents string[]
---@field highlights [string, [integer,integer], [integer,integer]][][]

---@alias dapjs.Marks {virt_text: string }

---@param marks table<string,dapjs.Marks>
---@param session_id integer
M.render_extmarks = function(marks, session_id)
    local state = require("dap-js.network.state")
    local ns = require("dap-js.globals").NAMESPACE

    for k, mark in pairs(marks) do
        local req = state.requests[session_id][k]

        req.state.extmark_id = api.nvim_buf_set_extmark(state.buf, ns, req.state.line, -1, {
            id = req.state.extmark_id,
            virt_text = { { mark.virt_text, "NvimDapViewVirtualTextUpdated" } },
            hl_mode = "combine",
        })
    end
end

---@param req dapjs.Request
---@return [string[], [string, [integer,integer], [integer,integer]][][], dapjs.Marks]
local render_request = function(req)
    local icons = require("dap-js.config").config.icons
    local state = req.state
    local line = state.line
    local request = req.request

    local method = request.method
    local path = request.path
    local host = request.host

    local content, highlights

    ---@type dapjs.Marks?
    local marks = nil

    if state.status == "pending" or state.status == "unknown" then
        local pending = state.status == "pending"
        local icon = pending and icons.pending or icons.unknown

        content = string.format("%s %s %s %s", icon, method, path, host)

        local hl_start = #icon + 1
        local hl_end = hl_start + #method

        local host_hl_start = hl_end + #path + 2

        highlights = {
            { "NvimDapViewWatchPending", { line, 0 }, { line, #icon } },
            { "NvimDapViewFunction", { line, hl_start }, { line, hl_end } },
            { "NvimDapViewVirtualText", { line, host_hl_start }, { line, -1 } },
        }

        -- "pending" marks are updated by the timer, we don't need to worry about them here
    elseif state.status == "received" or state.status == "finished" then
        local received = state.status == "received"
        local finished = not received
        local response = req.response

        local icon = received and icons.pending or icons.finished
        content = string.format("%s %d %s %s %s", icon, response.status, method, path, host)

        local hl_start = 0
        local hl_end = #icon

        local stat_hl_start = hl_end + 1
        local stat_hl_end = stat_hl_start + 3

        local method_hl_start = stat_hl_end + 1
        local method_hl_end = method_hl_start + #method

        local host_hl_start = method_hl_end + #path + 2

        local icon_hl = received and "NvimDapViewWatchPending" or "NvimDapViewExceptionFilterEnabled"

        highlights = {
            { icon_hl, { line, hl_start }, { line, hl_end } },
            { "NvimDapViewNumberDim", { line, stat_hl_start }, { line, stat_hl_end } },
            { "NvimDapViewFunction", { line, method_hl_start }, { line, method_hl_end } },
            { "NvimDapViewVirtualText", { line, host_hl_start }, { line, -1 } },
        }

        -- We also don't need to worry about the "received" state here, because it'll be drawn by the timer
        marks = finished and { virt_text = string.format("%.1fs", req.timestamp) } or nil
    elseif state.status == "failed" then
        local icon = icons.error
        local failure = req.failure

        content = string.format("%s %s %s %s %s", icon, failure.error_text, method, path, host)

        local hl_start = #icon + 1
        local hl_end = hl_start + #failure.error_text

        local method_hl_start = hl_end + 1
        local method_hl_end = method_hl_start + #method

        local host_hl_start = method_hl_end + #path + 2

        highlights = {
            { "NvimDapViewExceptionFilterDisabled", { line, 0 }, { line, #icon } },
            { "NvimDapViewWatchError", { line, hl_start }, { line, hl_end } },
            { "NvimDapViewFunction", { line, method_hl_start }, { line, method_hl_end } },
            { "NvimDapViewVirtualText", { line, host_hl_start }, { line, -1 } },
        }

        marks = { virt_text = string.format("%.1fs", req.timestamp) }
    end

    return { content, highlights, marks }
end

---@param session_id? integer
M.render = function(session_id)
    local state = require("dap-js.network.state")

    session_id = session_id or state.last_seen_session_id
    if session_id == nil then
        -- The view is disabled until the new session sends its first event
        -- This might happen when starting a new root session, which resets `last_seen_session_id`
        require("dap-view").show_view(require("dap-view.setup").config.winbar.default_section)
        return
    end
    state.last_seen_session_id = session_id

    ---@type table<integer,dapjs.Canvas>
    local canvas = { contents = {}, highlights = {} }

    ---@type table<string,dapjs.Marks>
    local marks = {}

    for k, _ in ipairs(state.requests_by_line) do
        state.requests_by_line[k] = nil
    end

    for k, req in pairs(state.requests[session_id] or {}) do
        local line = req.state.line + 1
        local contents, highlights, mark = unpack(render_request(req))

        canvas.contents[line] = contents
        canvas.highlights[line] = highlights
        state.requests_by_line[line] = req
        if mark then
            marks[k] = mark
        end
    end

    require("dap-js.util").set_lines(state.buf, 0, -1, false, canvas.contents)

    -- Always create a new namespace, to avoid growing a single namespace unbounded
    local old_ns = api.nvim_create_namespace(string.format("dap-js-network-hl-%d", tick))

    api.nvim_buf_clear_namespace(state.buf, old_ns, 0, -1)

    tick = tick + 1

    local ns = api.nvim_create_namespace(string.format("dap-js-network-hl-%d", tick))

    for _, highlights in ipairs(canvas.highlights) do
        for _, highlight in ipairs(highlights) do
            vim.hl.range(state.buf, ns, highlight[1], highlight[2], highlight[3])
        end
    end

    for k, mark in pairs(M.bump_timers(session_id)) do
        marks[k] = mark
    end

    M.render_extmarks(marks, session_id)
end

---@param session_id integer
M.bump_timers = function(session_id)
    local state = require("dap-js.network.state")

    ---@type table<string,dapjs.Marks>
    local marks = {}

    for k, req in pairs(state.requests[session_id] or {}) do
        if vim.tbl_contains({ "pending", "received" }, req.state.status) then
            local elapsed = (vim.uv.hrtime() - req.state.started_at) / 1e9
            marks[k] = { virt_text = string.format("%.1fs", elapsed) }
        end
    end

    return marks
end

return M
