local actions = require("dap-js.actions")

local at_cursor = require("dap-js.util").at_cursor

local api = vim.api

---@type table<'toggle' | 'insert' | 'remove' | 'update', dapjs.KeymapFun>
return {
    toggle = {
        ---@param opts dapjs.InstrumentationState
        fun = function(buf, opts)
            opts.xhr_enabled = at_cursor(
                actions.toggle,
                api.nvim_get_current_win(),
                buf,
                { offset = opts.offset, xhr = opts.xhr, xhr_enabled = opts.xhr_enabled }
            )
        end,
        desc = "toggle breakpoint",
    },
    insert = {
        ---@param opts dapjs.InstrumentationState
        fun = function(buf, opts)
            opts.offset = actions.insert(buf, { offset = opts.offset, xhr = opts.xhr, xhr_enabled = opts.xhr_enabled })
        end,
        desc = "insert XHR breakpoint",
    },
    remove = {
        ---@param opts dapjs.InstrumentationState
        fun = function(buf, opts)
            opts.offset, opts.xhr, opts.xhr_enabled = unpack(
                at_cursor(
                    actions.remove,
                    api.nvim_get_current_win(),
                    buf,
                    { offset = opts.offset, xhr = opts.xhr, xhr_enabled = opts.xhr_enabled }
                )
            )
        end,
        desc = "remove XHR breakpoint",
    },
    update = {
        fun = function(buf, opts)
            opts.xhr = at_cursor(
                actions.update,
                api.nvim_get_current_win(),
                buf,
                { offset = opts.offset, xhr = opts.xhr, xhr_enabled = opts.xhr_enabled }
            )
        end,
        desc = "update XHR breakpoint",
    },
}
