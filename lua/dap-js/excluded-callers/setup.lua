local M = {}

---@param config dapjs.ExcludedCallersViewConfig
M.setup = function(config)
    local api = vim.api

    local keymaps = require("dap-js.excluded-callers.keymaps")
    local xcallers = require("dap-js.excluded-callers")

    local shared = require("dap-js.shared.setup")

    local buf = shared.set_buf(xcallers.name, xcallers.ft, keymaps, config)

    -- There's no need to set up listeners (e.g., for switching sessions), this is handled by nvim-dap-view

    local is_win_set_up = false

    require("dap-view").register_view("xcallers", {
        keymap = config.trigger,
        label = config.label,
        cond = function(session)
            local excluded_callers = require("dap-view.state").excluded_callers

            return session
                and vim.tbl_contains({ "pwa-chrome", "pwa-node" }, session.config.type)
                and #excluded_callers > 0
        end,
        buffer = function()
            if not api.nvim_buf_is_valid(buf) then
                buf = shared.set_buf(xcallers.name, xcallers.ft, keymaps, config)
                is_win_set_up = false
            end

            return buf
        end,
        action = function()
            if not is_win_set_up then
                shared.find_wins_and_set_win_options(buf)
                is_win_set_up = true
            end

            require("dap-js.excluded-callers.render").render(buf)
        end,
    })
end

return M
