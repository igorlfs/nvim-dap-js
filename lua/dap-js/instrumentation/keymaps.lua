---@type table<dapjs.InstrumentationActions, dapjs.KeymapFun>
return {
    toggle = {
        fun = function()
            require("dap-js.util").at_cursor(require("dap-js.instrumentation.actions").toggle)
        end,
        desc = "toggle breakpoint",
    },
    insert = {
        fun = function()
            require("dap-js.instrumentation.actions").insert()
        end,
        desc = "insert XHR breakpoint",
    },
    remove = {
        fun = function()
            require("dap-js.util").at_cursor(require("dap-js.instrumentation.actions").remove)
        end,
        desc = "remove XHR breakpoint",
    },
    update = {
        fun = function()
            require("dap-js.util").at_cursor(require("dap-js.instrumentation.actions").update)
        end,
        desc = "update XHR breakpoint",
    },
}
