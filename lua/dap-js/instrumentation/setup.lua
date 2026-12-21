local M = {}

---@param config dapjs.InstrumentationViewConfig
M.setup = function(config)
    local api = vim.api

    local keymaps = require("dap-js.instrumentation.keymaps")
    local intrums = require("dap-js.instrumentation")

    local shared = require("dap-js.shared.setup")

    local buf = shared.set_buf(intrums.name, intrums.ft, keymaps, config)

    require("dap-js.instrumentation.listeners").setup_listeners()

    local is_win_set_up = false

    require("dap-view").register_view("instrumentation", {
        keymap = config.trigger,
        label = config.label,
        cond = function(session)
            return session and session.config.type == "pwa-chrome"
        end,
        buffer = function()
            if not api.nvim_buf_is_valid(buf) then
                buf = shared.set_buf(intrums.name, intrums.ft, keymaps, config)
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
end

return M
