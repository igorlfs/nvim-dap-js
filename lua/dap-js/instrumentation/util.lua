local M = {}

local calculate_catalog_index = function()
    ---@type (integer|[integer,integer])[]
    local index = {}

    for i, bp_group in ipairs(require("dap-js.instrumentation.resources").catalog) do
        index[#index + 1] = i
        for j, _ in ipairs(bp_group.breakpoints) do
            index[#index + 1] = { i, j }
        end
    end
    return index
end

M.enabled_xhr = function()
    local state = require("dap-js.instrumentation.state")

    ---@type string[]
    local enabled_xhr = {}

    for _, x in ipairs(state.xhr) do
        if x.enabled then
            enabled_xhr[#enabled_xhr + 1] = x.value
        end
    end

    return enabled_xhr
end

M.enabled_ids = function()
    local state = require("dap-js.instrumentation.state")

    ---@type string[]
    local enabled_ids = {}

    for _, custom_bp in ipairs(state.catalog) do
        for _, bp in ipairs(custom_bp.breakpoints) do
            if bp.enabled then
                enabled_ids[#enabled_ids + 1] = bp.id
            end
        end
    end

    return enabled_ids
end

M.catalog_index = calculate_catalog_index()

return M
