local M = {}

local hl = vim.hl
local api = vim.api

M.render = function()
    local state = require("dap-js.network.state")

    -- local sorted = vim.deepcopy(vim.iter(state.requests):enumerate():totable())
    --
    -- table.sort(sorted, function(a, b)
    --     return a[3].line < b[3].line
    -- end)
    -- -- table.sort(sorted, function(a, b)
    -- --     return a[2].line < b[2].line
    -- -- end)
    --
    -- local new = vim.iter(sorted)
    --     :map(function(v)
    --         return v[3]
    --     end)
    --     :totable()
    --
    -- for _, req in pairs(new) do
    --     M.render_request(state.buf, req)
    -- end
    for _, req in pairs(state.requests) do
        M.render_request(state.buf, req)
    end
    -- TODO wrapper to only render when dirty
    -- TODO due to the "index problem", we should change approach:
    -- instead of writing each line and its highlight, we should accumulate lines, write and then highlight all
    -- (much like e.g., the og scopes view)
    -- this might be better for PERF too?
end

---@param buf integer
---@param req dapjs.Request
M.render_request = function(buf, req)
    local ns = require("dap-js.globals").NAMESPACE
    local line = req.line
    local icons = require("dap-js.config").config.icons
    local data = req.content

    if req.status == "pending" then
        local content = string.format("%s %s %s %s", icons.pending, data.method, data.path, data.host)

        require("dap-js.util").set_lines(buf, line, line + 1, false, { content })

        hl.range(buf, ns, "NvimDapViewWatchPending", { line, 0 }, { line, #icons.pending })

        local hl_start = #icons.pending + 1
        local hl_end = hl_start + #data.method

        hl.range(buf, ns, "NvimDapViewFunction", { line, hl_start }, { line, hl_end })

        hl_start = hl_end + #data.path + 2

        hl.range(buf, ns, "NvimDapViewVirtualText", { line, hl_start }, { line, -1 })

        -- api.nvim_buf_set_extmark(buf, ns, line, -1, {
        --     id = data.extmark_id,
        --     virt_text = { { string.format("%.1fs", data.time), "NvimDapViewVirtualTextUpdated" } },
        --     hl_mode = "combine",
        -- })
        -- elseif req.status == "received" then
        --     local content =
        --         string.format("%s %d %s %s %s", icons.pending, data.status, data.method, data.path, data.host)
        --
        --     require("dap-js.util").set_lines(buf, line, line + 1, false, { content })
        --
        --     local hl_start = 0
        --     local hl_end = #icons.pending
        --
        --     hl.range(buf, ns, "NvimDapViewWatchPending", { line, hl_start }, { line, hl_end })
        --
        --     hl_start = hl_end + 1
        --     hl_end = hl_start + 3
        --
        --     hl.range(buf, ns, "NvimDapViewNumberDim", { line, hl_start }, { line, hl_end })
        --
        --     hl_start = hl_end + 1
        --     hl_end = hl_start + #data.method
        --
        --     hl.range(buf, ns, "NvimDapViewFunction", { line, hl_start }, { line, hl_end })
        --
        --     hl_start = hl_end + #data.path + 2
        --
        --     hl.range(buf, ns, "NvimDapViewVirtualText", { line, hl_start }, { line, -1 })
        -- elseif req.status == "finished" then
        --     local content =
        --         string.format("%s %d %s %s %s", icons.finished, data.status, data.method, data.path, data.host)
        --
        --     require("dap-js.util").set_lines(buf, line, line + 1, false, { content })
        --
        --     local hl_start = 0
        --     local hl_end = #icons.finished
        --
        --     hl.range(buf, ns, "NvimDapViewExceptionFilterEnabled", { line, hl_start }, { line, hl_end })
        --
        --     hl_start = hl_end + 1
        --     hl_end = hl_start + 3
        --
        --     hl.range(buf, ns, "NvimDapViewNumberDim", { line, hl_start }, { line, hl_end })
        --
        --     hl_start = hl_end + 1
        --     hl_end = hl_start + #data.method
        --
        --     hl.range(buf, ns, "NvimDapViewFunction", { line, hl_start }, { line, hl_end })
        --
        --     hl_start = hl_end + #data.path + 2
        --
        --     hl.range(buf, ns, "NvimDapViewVirtualText", { line, hl_start }, { line, -1 })
        --
        --     local virt_text = { string.format("%.1fs", req.timestamp), "NvimDapViewVirtualTextUpdated" }
        --
        --     -- api.nvim_buf_set_extmark(buf, require("dap-js.globals").NAMESPACE, line, -1, {
        --     --     id = data.extmark_id,
        --     --     virt_text = { virt_text },
        --     --     hl_mode = "combine",
        --     -- })
    end
end

return M
