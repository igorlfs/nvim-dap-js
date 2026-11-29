local M = {}

---@param config dapjs.ExcludedCallersViewConfig
M.setup = function(config)
    local api = vim.api

    local buf = api.nvim_create_buf(false, false)

    local keymaps = require("dap-js.excluded-callers.keymaps").keymaps
    local name = require("dap-js.excluded-callers").name

    local shared = require("dap-js.shared.setup")

    shared.set_buf(buf, name, "dap-js-xcallers", keymaps, config)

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
            return buf
        end,
        action = function()
            if not is_win_set_up then
                shared.set_win_options(api.nvim_get_current_win())
                is_win_set_up = true
            end

            require("dap-js.excluded-callers.render").render(buf)
        end,
    })
end

return M
