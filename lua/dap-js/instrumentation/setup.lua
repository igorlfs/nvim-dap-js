local M = {}

---@param config dapjs.InstrumentationViewConfig
M.setup = function(config)
    local api = vim.api

    -- TODO what if someone deletes the buffer?
    local buf = api.nvim_create_buf(false, false)

    local keymaps = require("dap-js.instrumentation.keymaps").keymaps
    local name = require("dap-js.instrumentation").name
    local shared = require("dap-js.shared.setup")

    shared.set_buf(buf, name, "dap-js-instrumentation", keymaps, config)

    require("dap").listeners.on_session[require("dap-js.globals").PLUGIN_ID] = function(_, new)
        if new and new.config.type == "pwa-chrome" and new.initialized then
            coroutine.wrap(function()
                local util = require("dap-js.instrumentation.util")

                local err, _ =
                    new:request("setCustomBreakpoints", { ids = util.enabled_ids(), xhr = util.enabled_xhr() })
                if err then
                    vim.notify(string.format("Error setting custom breakpoints: %s", tostring(err)))
                end
            end)()
        end
    end

    local is_win_set_up = false

    require("dap-view").register_view("instrumentation", {
        keymap = config.trigger,
        label = config.label,
        cond = function(session)
            return session and session.config.type == "pwa-chrome"
        end,
        buffer = function()
            return buf
        end,
        action = function()
            if not is_win_set_up then
                shared.set_win_options(api.nvim_get_current_win())
                is_win_set_up = true
            end

            require("dap-js.instrumentation.render").render_catalog(buf)
        end,
    })
end

return M
