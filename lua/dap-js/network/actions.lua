local M = {}

local api = vim.api
local uri = vim.uri

---@param sessions table<number, dap.Session>
---@param id number
---@return dap.Session?
local function rec_get_session(sessions, id)
    local session = sessions[id]
    if session then
        return session
    end
    for _, s in pairs(sessions) do
        local result = rec_get_session(s.children, id)
        if result then
            return result
        end
    end
    return nil
end

---@param session_id? integer
M.clear_log = function(session_id)
    local state = require("dap-js.network.state")

    session_id = session_id or state.last_seen_session_id
    if not session_id then
        vim.notify("Session not found")
        return
    end

    state.requests[session_id] = {}

    require("dap-view").jump_to_view(require("dap-view.setup").config.winbar.default_section)
end

---@param line integer
M.copy_url = function(line)
    local req = require("dap-js.network.state").requests_by_line[line]

    if req then
        vim.fn.setreg("+", req.request.url)

        vim.notify("Copied URL to the clipboard")
    end
end

---@param line integer
M.replay_request = function(line)
    local req = require("dap-js.network.state").requests_by_line[line]

    if req then
        local fmt = require("dap-view.util.fmt")

        local state = require("dap-js.network.state")

        local session_id = state.last_seen_session_id
        if not session_id then
            vim.notify("Session not found")
            return
        end

        local session = rec_get_session(require("dap").sessions(), session_id)
        if not session then
            vim.notify("Session not found")
            return
        end

        coroutine.wrap(function()
            local err, _ = session:request("networkCall", {
                method = "replayXHR",
                params = { requestId = req.id },
            })

            if err then
                vim.notify(string.format("Error replaying request: %s", fmt.dap_error(err)))
            end
        end)()
    end
end

---@param line integer
M.open_response_body = function(line)
    local req = require("dap-js.network.state").requests_by_line[line]

    if req then
        -- vscode's code says "a request that is paused in the response state"
        if req.state.status ~= "finished" then
            vim.notify("Can only fetch body for finished requests")
            return
        end

        local state = require("dap-js.network.state")

        local session_id = state.last_seen_session_id
        if not session_id then
            vim.notify("Session not found")
            return
        end

        local util = require("dap-js.network.util")

        local fname = string.format("dap-js://%d/%s/body", session_id, req.id)

        local id = string.format("%d+%s", session_id, req.id)

        local cached = state.response_bodies[id]
        if cached then
            if cached.binary then
                vim.notify("Response contains binary data")
                return
            end
            local buf = uri.to_buf(uri.from_fname(fname))

            api.nvim_open_tabpage(buf, true, {})
            return
        end

        local session = rec_get_session(require("dap").sessions(), session_id)
        if not session then
            vim.notify("Session not found")
            return
        end

        local fmt = require("dap-view.util.fmt")

        coroutine.wrap(function()
            local err, result = session:request("networkCall", {
                method = "getResponseBody",
                params = { requestId = req.id },
            })

            if err then
                vim.notify(string.format("Error fetching response body: %s", fmt.dap_error(err)))
                return
            end

            if result == nil then
                vim.notify("Body not available")
                return
            end

            ---@cast result {body: string; base64Encoded: boolean}

            local body = result.body

            -- Why would this an option if it were not for a possible use case?
            -- Can't put my finger on it
            if result.base64Encoded then
                body = vim.base64.decode(body)
            end

            local binary = not util.is_utf8(body)

            state.response_bodies[id] = { body = body, binary = binary }

            if binary then
                vim.notify("Response contains binary data")
                return
            end

            local buf = uri.to_buf(uri.from_fname(fname))

            -- maybe switchbuf? yada, yada, yada
            api.nvim_open_tabpage(buf, true, {})
        end)()
    end
end

---@param line integer
M.to_curl = function(line)
    local req = require("dap-js.network.state").requests_by_line[line]

    if req then
        local state = require("dap-js.network.state")

        local session_id = state.last_seen_session_id

        ---@type dap.Session?
        local session
        if session_id then
            session = rec_get_session(require("dap").sessions(), session_id)
        end

        coroutine.wrap(function()
            local curl = require("dap-js.network.curl").to_curl(req, session)

            local fname = string.format("dap-js://%d/%s/", session_id or 0, req.id)

            local id = string.format("%d+%s", session_id or 0, req.id)

            local buf = uri.to_buf(uri.from_fname(fname))

            state.curls[id] = curl

            api.nvim_open_tabpage(buf, true, {})
        end)()
    end
end

return M
