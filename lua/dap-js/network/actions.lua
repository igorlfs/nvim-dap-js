local M = {}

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
    assert(session_id)

    state.requests[session_id] = {}

    require("dap-view").jump_to_view(require("dap-view.setup").config.winbar.default_section)
end

---@param line integer
M.copy_url = function(line)
    local req = require("dap-js.network.state").requests_by_line[line]

    if req then
        vim.fn.setreg("+", req.url)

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
        assert(session_id, "has session id")

        local session = rec_get_session(require("dap").sessions(), session_id)
        if not session then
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

return M
