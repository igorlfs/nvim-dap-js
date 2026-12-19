local M = {}

---@param config dapjs.InstrumentationViewConfig
M.setup = function(config)
    local api = vim.api

    local buf = api.nvim_create_buf(false, false)

    local keymaps = require("dap-js.instrumentation.keymaps").keymaps
    local intrums = require("dap-js.instrumentation")

    local shared = require("dap-js.shared.setup")

    shared.set_buf(buf, intrums.name, intrums.ft, keymaps, config)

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

    local is_win_set_up = false

    require("dap-view").register_view("instrumentation", {
        keymap = config.trigger,
        label = config.label,
        cond = function(session)
            return session and session.config.type == "pwa-chrome"
        end,
        buffer = function()
            if not api.nvim_buf_is_valid(buf) then
                buf = api.nvim_create_buf(false, false)
                shared.set_buf(buf, intrums.name, intrums.ft, keymaps, config)
                is_win_set_up = false
            end

            return buf
        end,
        action = function()
            if not is_win_set_up then
                shared.find_wins_and_set_win_options(buf)
                is_win_set_up = true
            end

            require("dap-js.instrumentation.render").render(buf)
        end,
    })

    api.nvim_create_autocmd("BufUnload", {
        pattern = intrums.name,
        callback = function()
            vim.schedule(function()
                if api.nvim_buf_is_valid(buf) then
                    api.nvim_buf_delete(buf, { force = true })
                end
            end)
        end,
    })
end

return M
