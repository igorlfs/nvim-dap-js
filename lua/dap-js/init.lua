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
    end,
})

api.nvim_create_autocmd("SessionLoadPost", {
    callback = function()
        require("dap-js.instrumentation.session").restore()
        require("dap-js.instrumentation.session").cleanup()

        require("dap-js.util").wipe_buf(require("dap-js.excluded-callers").name)
    end,
})

api.nvim_create_autocmd("FileType", {
    pattern = { "javascript", "typescript" },
    callback = function(args)
        local fname = vim.fn.fnamemodify(args.file, ":.")

        if not string.match(fname, "%-pretty%.js") then
            api.nvim_buf_create_user_command(args.buf, "DapJSPrettySource", function()
                require("dap-js.cmds").pretty_source()
            end)
        end
    end,
})
