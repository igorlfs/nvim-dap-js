local M = {}

M.setup_listeners = function()
    require("dap").listeners.on_session[require("dap-js.globals").PLUGIN_ID] = function(_, new)
        if new and new.config.type == "pwa-chrome" and new.initialized then
            coroutine.wrap(function()
                local util = require("dap-js.instrumentation.util")

                local err, _ = new:request(
                    "setCustomBreakpoints",
                    { ids = util.enabled_ids(), xhr = util.enabled_xhr() }
                )
                if err then
                    vim.notify(string.format("Error setting custom breakpoints: %s", tostring(err)))
                end
            end)()
        end
    end
end

return M
