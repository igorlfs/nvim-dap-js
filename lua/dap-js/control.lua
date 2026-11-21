local M = {}

---@param xhr dapjs.XHRBreakpoint[]
M.update_breakpoints = function(xhr)
    local enabled_ids = require("dap-js.util").enabled_ids()
    local enabled_xhr = require("dap-js.util").enabled_xhr(xhr)

    for _, session in pairs(require("dap-js.util").fold_sessions(require("dap").sessions(), {})) do
        if session.config.type == "pwa-chrome" and session.initialized then
            session:request("setCustomBreakpoints", { ids = enabled_ids, xhr = enabled_xhr })
        end
    end
end

return M
