local api = vim.api

local config = require("dap-js.config").config

require("dap").listeners.before.initialize[require("dap-js.globals").PLUGIN_ID] = function()
    require("dap-js.instrumentation.setup").setup(config.views.instrumentation)

    return true
end

api.nvim_create_autocmd("SessionWritePre", {
    callback = function()
        require("dap-js.instrumentation.session").save()
    end,
})

api.nvim_create_autocmd("SessionLoadPost", {
    callback = function()
        require("dap-js.instrumentation.session").restore()
        require("dap-js.instrumentation.session").cleanup()
    end,
})
