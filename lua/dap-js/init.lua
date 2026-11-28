local api = vim.api

local config = require("dap-js.config").config

require("dap").listeners.before.initialize[require("dap-js.globals").PLUGIN_ID] = function()
    require("dap-js.instrumentation.setup").setup(config.views.instrumentation)
    require("dap-js.excluded-callers.setup").setup(config.views.excluded_callers)

    return true
end

api.nvim_create_autocmd("SessionWritePre", {
    callback = function()
        require("dap-js.instrumentation.session").save()
        -- TODO restoring the excluded callers might be overkill? Should be done on nvd if requested
    end,
})

api.nvim_create_autocmd("SessionLoadPost", {
    callback = function()
        require("dap-js.instrumentation.session").restore()
        require("dap-js.instrumentation.session").cleanup()
    end,
})
