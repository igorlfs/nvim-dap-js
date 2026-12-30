local M = {}

local uv = vim.uv

---@param interval number
---@param callback fun():nil
M.setInterval = function(interval, callback)
    local timer = assert(uv.new_timer())
    timer:start(interval, interval, function()
        callback()
    end)
    return timer
end

---@param timer uv.uv_timer_t
M.clearInterval = function(timer)
    timer:stop()
    timer:close()
end

---@param session? dap.Session
M.view_session_id = function(session)
    local state = require("dap-js.network.state")

    if session and session.parent then
        return session.id
    end

    return state.last_seen_session_id
end

return M
