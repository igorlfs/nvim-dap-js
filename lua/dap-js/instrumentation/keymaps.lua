local M = {}

---@type table<dapjs.InstrumentationActions, dapjs.KeymapFun>
M.keymaps = {
    toggle = {
        fun = function(buf)
            require("dap-js.util").at_cursor(require("dap-js.instrumentation.actions").toggle, buf)
        end,
        desc = "toggle breakpoint",
    },
    insert = {
        fun = function(buf)
            require("dap-js.instrumentation.actions").insert(buf)
        end,
        desc = "insert XHR breakpoint",
    },
    remove = {
        fun = function(buf)
            require("dap-js.util").at_cursor(require("dap-js.instrumentation.actions").remove, buf)
        end,
        desc = "remove XHR breakpoint",
    },
    update = {
        fun = function(buf)
            require("dap-js.util").at_cursor(require("dap-js.instrumentation.actions").update, buf)
        end,
        desc = "update XHR breakpoint",
    },
}

return M
