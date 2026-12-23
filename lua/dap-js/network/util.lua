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

return M
