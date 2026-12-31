---@type table<dapjs.NetworkActions, dapjs.KeymapFun>
return {
    clear = {
        fun = function()
            require("dap-js.network.actions").clear_log()
        end,
        desc = "clear network log",
    },
    open_response_body = {
        fun = function()
            require("dap-js.util").at_cursor(require("dap-js.network.actions").open_response_body)
        end,
        desc = "open response body",
    },
    replay = {
        fun = function()
            require("dap-js.util").at_cursor(require("dap-js.network.actions").replay_request)
        end,
        desc = "replay request",
    },
    copy_url = {
        fun = function()
            require("dap-js.util").at_cursor(require("dap-js.network.actions").copy_url)
        end,
        desc = "copy request URL",
    },
    to_curl = {
        fun = function()
            require("dap-js.util").at_cursor(require("dap-js.network.actions").to_curl)
        end,
        desc = "view request as cURL",
    },
}
