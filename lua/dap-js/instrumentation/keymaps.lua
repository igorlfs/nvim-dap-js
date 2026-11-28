local M = {}

local actions = require("dap-js.instrumentation.actions")

local at_cursor = require("dap-js.util").at_cursor

---@type table<dapjs.InstrumentationActions, dapjs.KeymapFun>
M.keymaps = {
    toggle = {
        fun = function(buf)
            at_cursor(actions.toggle, buf)
        end,
        desc = "toggle breakpoint",
    },
    insert = {
        fun = function(buf)
            actions.insert(buf)
        end,
        desc = "insert XHR breakpoint",
    },
    remove = {
        fun = function(buf)
            at_cursor(actions.remove, buf)
        end,
        desc = "remove XHR breakpoint",
    },
    update = {
        fun = function(buf)
            at_cursor(actions.update, buf)
        end,
        desc = "update XHR breakpoint",
    },
}

return M
