local M = {}

---@param config dapjs.InstrumentationViewConfig
M.setup = function(config)
    require("dap-js.instrumentation.listeners").setup_listeners()

    -- TODO if someone ask, this could be made configurable
    local is_chrome_session = function(session) return session and session.config.type == "pwa-chrome" end

    require("dap-js.shared.setup").register_view(require("dap-js.instrumentation"), config, is_chrome_session)
end

return M
