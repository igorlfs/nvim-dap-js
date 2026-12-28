local M = {}

---@param config dapjs.ExcludedCallersViewConfig
M.setup = function(config)
    -- There's no need to set up listeners (e.g., for switching sessions), this is handled by nvim-dap-view

    local has_excluded_callers = function(session)
        local excluded_callers = require("dap-view.state").excluded_callers

        return session
            and vim.tbl_contains({ "pwa-chrome", "pwa-node" }, session.config.type)
            and #excluded_callers > 0
    end

    require("dap-js.shared.setup").register_view(
        require("dap-js.excluded-callers"),
        config,
        has_excluded_callers
    )
end

return M
