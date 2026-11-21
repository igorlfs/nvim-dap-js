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
---@param cb fun(line: integer, buf: integer, opts: T): K
---@param winnr integer
---@param buf integer
---@param opts T
---@return K
M.at_cursor = function(cb, winnr, buf, opts)
    local cursor_line = api.nvim_win_get_cursor(winnr)[1]

    return cb(cursor_line, buf, opts)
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

M.enabled_ids = function()
    local catalog = require("dap-js.catalog")

    ---@type string[]
    local enabled_ids = {}

    for _, custom_bp in ipairs(catalog) do
        for _, bp in ipairs(custom_bp.breakpoints) do
            if bp.enabled then
                enabled_ids[#enabled_ids + 1] = bp.id
            end
        end
    end

    return enabled_ids
end

---@param xhr dapjs.XHRBreakpoint[]
M.enabled_xhr = function(xhr)
    ---@type string[]
    local enabled_xhr = {}

    for _, x in ipairs(xhr) do
        if x.enabled then
            enabled_xhr[#enabled_xhr + 1] = x.value
        end
    end

    return enabled_xhr
end

return M
