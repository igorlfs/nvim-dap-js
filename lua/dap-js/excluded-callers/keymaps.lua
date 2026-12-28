---@type table<dapjs.ExcludedCallersActions, dapjs.KeymapFun>
return {
    clear = {
        fun = function()
            require("dap-js.excluded-callers.actions").clear()
        end,
        desc = "clear all excluded callers",
    },
    remove = {
        fun = function()
            require("dap-js.util").at_cursor(require("dap-js.excluded-callers.actions").remove)
        end,
        desc = "remove excluded caller",
    },
    jump_to_caller = {
        fun = function()
            require("dap-js.util").at_cursor(require("dap-js.excluded-callers.actions").jump_to_caller)
        end,
        desc = "jump to caller",
    },
    jump_to_target = {
        fun = function()
            require("dap-js.util").at_cursor(require("dap-js.excluded-callers.actions").jump_to_target)
        end,
        desc = "jump to target",
    },
}
