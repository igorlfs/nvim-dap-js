local M = {}

M.pretty_source = function()
    local dap = require("dap")

    local session = dap.session()

    if session == nil then
        vim.notify("No active session")
        return
    end

    if not vim.tbl_contains({ "pwa-chrome", "pwa-node" }, session.config.type) then
        vim.notify("No ongoing JS debug session")
        return
    end

    -- TODO handle other sources?
    local frame = session.current_frame

    if frame == nil then
        vim.notify("No frame selected")
        return
    end

    coroutine.wrap(function()
        local err, _ = session:request("prettyPrintSource", { source = frame.source })

        if err then
            vim.notify(string.format("Error making pretty print request: %s", tostring(err)))
        end
    end)()
end

return M
