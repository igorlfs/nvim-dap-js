local M = {}

local json = vim.json

M.save = function()
    local state = require("dap-js.instrumentation.state")

    vim.g.DapJSXHR = json.encode(state.xhr)
    vim.g.DapJSXHREnabled = json.encode(state.xhr_enabled)
    vim.g.DapJSCatalog = json.encode(state.catalog)
end

M.restore = function()
    local state = require("dap-js.instrumentation.state")

    local catalog = require("dap-js.instrumentation.resources").catalog
    local decoded = json.decode(vim.g.DapJSCatalog or "null")
    state.catalog = decoded ~= vim.NIL and decoded or catalog

    state.xhr = json.decode(vim.g.DapJSXHR or "{}")

    state.xhr_enabled = json.decode(vim.g.DapJSXHREnabled or "true")
end

M.cleanup = function()
    require("dap-js.util").wipe_buf(require("dap-js.instrumentation").buf_name)
end

return M
