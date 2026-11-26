local M = {}

local api = vim.api

---@param buf integer
---@param opts dapjs.InstrumentationState
M.setup_buf = function(buf, opts)
    local instrumentation = require("dap-js.instrumentation")

    api.nvim_buf_set_name(buf, instrumentation.name)

    M.setup_buf_options(buf)
    M.setup_buf_keymaps(buf, opts)

    require("dap-view").set_base_keymaps(buf)

    M.setup_listeners(opts.xhr)
end

---@param win integer
M.setup_win_options = function(win)
    local w = vim.wo[win][0]
    w.scrolloff = 99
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
M.setup_buf_options = function(buf)
    local b = vim.bo[buf]
    b.buftype = "nofile"
    b.swapfile = false
    b.modifiable = false
    b.filetype = "dap-js-instrumentation"
end

---@param buf integer
---@param opts dapjs.InstrumentationState
M.setup_buf_keymaps = function(buf, opts)
    local actions = require("dap-js.instrumentation.keymaps")

    for _, view in pairs(vim.g.dap_js.views) do
        for k, keys in pairs(view.keymaps) do
            local action = actions[k]

            if type(keys) == "string" then
                keys = { keys }
            end

            for _, lhs in ipairs(keys) do
                vim.keymap.set("n", lhs, function()
                    action.fun(buf, opts)
                end, { nowait = true, desc = action.desc, buf = buf })
            end
        end
    end
end

---@param xhr dapjs.XHRBreakpoint[]
M.setup_listeners = function(xhr)
    local dap = require("dap")

    local util = require("dap-js.util")

    dap.listeners.on_session["dap-js"] = function(_, new)
        if new and new.config.type == "pwa-chrome" and new.initialized then
            new:request("setCustomBreakpoints", { ids = util.enabled_ids(), xhr = util.enabled_xhr(xhr) })
        end
    end
end

return M
