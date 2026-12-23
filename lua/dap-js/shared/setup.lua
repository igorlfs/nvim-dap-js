local M = {}

local api = vim.api

---This seems to handle `:bd` and `:bw` cleanly
---@param buf integer
---@param pattern string
---@param cb? fun():nil
local set_buf_unload = function(buf, pattern, cb)
    api.nvim_create_autocmd("BufUnload", {
        pattern = pattern,
        callback = function()
            if cb then
                cb()
            end
            vim.schedule(function()
                if api.nvim_buf_is_valid(buf) then
                    api.nvim_buf_delete(buf, { force = true })
                end
            end)
        end,
    })
end

---@param buf integer
---@param config dapjs.ViewConfig
---@param keymaps table<string, dapjs.KeymapFun>
local set_buf_keymaps = function(buf, config, keymaps)
    for k, keys in pairs(config.keymaps) do
        local action = keymaps[k]

        if type(keys) == "string" then
            keys = { keys }
        end

        for _, lhs in ipairs(keys) do
            vim.keymap.set("n", lhs, function()
                action.fun(buf)
            end, { nowait = true, desc = action.desc, buf = buf })
        end
    end
end

---@param buf integer
---@param ft string
local set_buf_options = function(buf, ft)
    local b = vim.bo[buf]
    b.buftype = "nofile"
    b.swapfile = false
    b.modifiable = false
    b.filetype = ft
end

---@param name string
---@param ft string
---@param keymaps table<string,dapjs.KeymapFun>
---@param config dapjs.ViewConfig
---@param cb? fun():nil
M.set_buf = function(name, ft, keymaps, config, cb)
    local buf = api.nvim_create_buf(false, false)

    api.nvim_buf_set_name(buf, name)

    set_buf_options(buf, ft)

    set_buf_keymaps(buf, config, keymaps)

    -- TODO maybe I should override `g?` for each buf
    require("dap-view").set_base_keymaps(buf)

    set_buf_unload(buf, name, cb)

    return buf
end

---@param win integer
local set_win_options = function(win)
    local w = vim.wo[win][0]
    w.wrap = false
    w.number = false
    w.relativenumber = false
    w.cursorlineopt = "line"
    w.cursorline = true
    w.statuscolumn = ""
    w.foldcolumn = "0"
    w.winfixbuf = true
end

---@param buf integer
M.find_wins_and_set_win_options = function(buf)
    local wins = require("dap-js.util").find_wins_by_buf(buf)
    for _, w in ipairs(wins) do
        set_win_options(w)
    end
end

return M
