local M = {}

local api = vim.api

---@param buf integer
---@param start integer
---@param end_ integer
---@param strict_indexing boolean
---@param replacement string[]
M.set_lines = function(buf, start, end_, strict_indexing, replacement)
    vim.bo[buf].modifiable = true
    api.nvim_buf_set_lines(buf, start, end_, strict_indexing, replacement)
    vim.bo[buf].modifiable = false
end

---@generic T, K
---@param cb fun(line: integer, buf: integer): K
---@param buf integer
---@return K
M.at_cursor = function(cb, buf)
    local win = api.nvim_get_current_win()

    local cursor_line = api.nvim_win_get_cursor(win)[1]

    return cb(cursor_line, buf)
end

---@param sessions table<number,dap.Session>
---@param acc dap.Session[]
---@return dap.Session[]
local function fold_sessions(sessions, acc)
    for _, session in pairs(sessions) do
        table.insert(acc, session)

        for _, child in pairs(session.children) do
            fold_sessions({ child }, acc)
        end
    end
    return acc
end

M.fold_sessions = fold_sessions

---@param buf_name string
M.wipe_buf = function(buf_name)
    for _, b in ipairs(api.nvim_list_bufs()) do
        local name = api.nvim_buf_get_name(b)

        if name == buf_name then
            api.nvim_buf_delete(b, { force = true })

            break
        end
    end
end

---@param buf integer
---@return integer[]
M.find_wins_by_buf = function(buf)
    local wins = {}
    for _, w in ipairs(api.nvim_list_wins()) do
        local b = api.nvim_win_get_buf(w)
        if b == buf then
            wins[#wins + 1] = w
        end
    end
    return wins
end

---@param win? integer
---@param buf integer
M.switch_win = function(win, buf)
    if win == nil then
        api.nvim_open_tabpage(buf, true, {})
    else
        api.nvim_win_call(win, function()
            api.nvim_set_current_buf(buf)
        end)

        api.nvim_set_current_win(win)
    end
end

return M
