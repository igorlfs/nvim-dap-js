local M = {}

local api = vim.api

---This seems to handle `:bd` and `:bw` cleanly
---@param buf integer
---@param pattern string
local set_buf_unload = function(buf, pattern)
    api.nvim_create_autocmd("BufUnload", {
        pattern = pattern,
        callback = function()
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
                action.fun()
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

---@param view dapjs.View
---@param keymaps table<string,dapjs.KeymapFun>
---@param config dapjs.ViewConfig
local set_buf = function(view, keymaps, config)
    local buf = api.nvim_create_buf(false, false)

    api.nvim_buf_set_name(buf, view.buf_name)

    set_buf_options(buf, view.ft)

    set_buf_keymaps(buf, config, keymaps)

    -- TODO maybe I should override `g?` for each buf
    require("dap-view").set_base_keymaps(buf)

    set_buf_unload(buf, view.buf_name)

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

---@param view dapjs.View
---@param config dapjs.ViewConfig
---@param cond fun(session: dap.Session):boolean
---@param buf_cb? fun():nil
M.register_view = function(view, config, cond, buf_cb)
    local name = view.view_name

    local keymaps = require("dap-js." .. name .. ".keymaps")
    local state = require("dap-js." .. name .. ".state")

    local is_win_set_up = false

    require("dap-view").register_view(name, {
        keymap = config.trigger,
        label = config.label,
        cond = cond,
        buffer = function()
            if not state.buf or not api.nvim_buf_is_valid(state.buf) then
                state.buf = set_buf(view, keymaps, config)
                if buf_cb then
                    buf_cb()
                end
                is_win_set_up = false
            end

            return state.buf
        end,
        action = function()
            if not is_win_set_up then
                M.find_wins_and_set_win_options(state.buf)
                is_win_set_up = true
            end

            local render = require("dap-js." .. name .. ".render")

            render.render()
        end,
    })
end

return M
