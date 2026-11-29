local M = {}

---@param buf integer
M.render = function(buf)
    local ns = require("dap-js.globals").NAMESPACE
    local state = require("dap-js.instrumentation.state")
    local icons = require("dap-js.config").config.icons

    ---@type {len: integer, enabled: boolean}[]
    local icon_highlights = {}

    local xhr_icon = state.xhr_enabled and icons.enabled or icons.disabled

    local hint = #state.xhr ~= 0 and "" or " (None)"

    ---@type string[]
    local content = { string.format(" %s  XHR Breakpoints%s", xhr_icon, hint) }
    icon_highlights[#icon_highlights + 1] = { len = #xhr_icon + 1, enabled = state.xhr_enabled }

    local tabstop = vim.bo[buf].tabstop

    for _, x in ipairs(state.xhr) do
        local icon = x.enabled and icons.enabled or icons.disabled

        local value = x.value == "" and "Any XHR or fetch" or x.value

        content[#content + 1] = string.format("\t %s  %s", icon, value)

        icon_highlights[#icon_highlights + 1] = { len = #icon + tabstop, enabled = x.enabled }
    end

    for _, custom_bp in ipairs(state.catalog) do
        local icon = custom_bp.enabled and icons.enabled or icons.disabled

        content[#content + 1] = string.format(" %s  %s", icon, custom_bp.name)

        icon_highlights[#icon_highlights + 1] = { len = #icon + 1, enabled = custom_bp.enabled }

        for _, bp in ipairs(custom_bp.breakpoints) do
            local inner_icon = bp.enabled and icons.enabled or icons.disabled

            content[#content + 1] = string.format("\t %s  %s", inner_icon, bp.title)

            icon_highlights[#icon_highlights + 1] = { len = #icon + tabstop, enabled = bp.enabled }
        end
    end

    require("dap-js.util").set_lines(buf, 0, -1, false, content)

    for i, hl in ipairs(icon_highlights) do
        local hl_type = hl.enabled and "Enabled" or "Disabled"

        vim.hl.range(buf, ns, "NvimDapViewExceptionFilter" .. hl_type, { i - 1, 0 }, { i - 1, hl.len })
    end
end

return M
