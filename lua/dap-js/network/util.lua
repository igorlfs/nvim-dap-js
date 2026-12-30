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

---Clanker code
---@param s string
M.is_utf8 = function(s)
    local i, n = 1, #s
    while i <= n do
        local c = s:byte(i)
        if c < 0x80 then
            i = i + 1
        else
            local len, min
            if c >= 0xC2 and c <= 0xDF then
                len, min = 2, 0x80
            elseif c >= 0xE0 and c <= 0xEF then
                len, min = 3, 0x800
            elseif c >= 0xF0 and c <= 0xF4 then
                len, min = 4, 0x10000
            else
                return false
            end
            if i + len - 1 > n then return false end
            local cp = c % (2 ^ (7 - len))
            for j = i + 1, i + len - 1 do
                local b = s:byte(j)
                if b < 0x80 or b > 0xBF then return false end
                cp = cp * 64 + (b - 0x80)
            end
            if cp < min or cp > 0x10FFFF or (cp >= 0xD800 and cp <= 0xDFFF) then return false end
            i = i + len
        end
    end
    return true
end

return M
