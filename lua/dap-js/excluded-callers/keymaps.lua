local M = {}

---@type table<dapjs.ExcludedCallersActions, dapjs.KeymapFun>
M.keymaps = {
    clear = {
        fun = function()
            require("dap-js.excluded-callers.actions").clear()
        end,
        desc = "clear all excluded callers",
    },
    remove = {
        fun = function(buf)
            require("dap-js.util").at_cursor(require("dap-js.excluded-callers.actions").remove, buf)
        end,
        desc = "remove excluded caller",
    },
    jump_to_caller = {
        fun = function(buf)
            require("dap-js.util").at_cursor(require("dap-js.excluded-callers.actions").jump_to_caller, buf)
        end,
        desc = "jump to caller",
    },
    jump_to_target = {
        fun = function(buf)
            require("dap-js.util").at_cursor(require("dap-js.excluded-callers.actions").jump_to_target, buf)
        end,
        desc = "jump to target",
    },
}

return M
