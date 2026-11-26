local api = vim.api
local json = vim.json

local offset = 1

---@class dapjs.XHRBreakpoint
---@field value string
---@field enabled boolean

---@type dapjs.XHRBreakpoint[]
local xhr = {}
local xhr_enabled = true

local dv = require("dap-view.config").config

---@class dapjs.InstrumentationKeymapsConfig
---@field toggle string|string[]
---@field insert string|string[]
---@field remove string|string[]
---@field update string|string[]

---@class dapjs.ViewConfig
---@field label string|fun(width: integer, current: string): string
---@field trigger string
---@field keymaps dapjs.InstrumentationKeymapsConfig

---@class dapjs.ViewsConfig
---@field instrumentation dapjs.ViewConfig

---@class dapjs.IconConfig
---@field disabled string
---@field enabled string

---@class dapjs.Config
---@field icons dapjs.IconConfig
---@field views dapjs.ViewsConfig

---@type dapjs.Config
-- TODO obviously, users need a way to "extend" this
vim.g.dap_js = {
    views = {
        instrumentation = {
            label = "Instrumentation",
            trigger = "X",
            keymaps = {
                toggle = "<CR>",
                insert = "i",
                remove = "d",
                update = "u",
            },
        },
    },
    icons = {
        enabled = dv.icons.enabled,
        disabled = dv.icons.disabled,
    },
}

local dap = require("dap")

dap.listeners.before.initialize["dap-js"] = function()
    local instrumentation = vim.g.dap_js.views.instrumentation
    local buf = api.nvim_create_buf(false, false)
    local setup = require("dap-js.instrumentation.setup")

    setup.setup_buf(buf, { offset = offset, xhr = xhr, xhr_enabled = xhr_enabled })

    local is_win_set_up = false

    require("dap-view").register_view("instrumentation", {
        keymap = instrumentation.trigger,
        label = instrumentation.label,
        cond = function(session)
            return session and session.config.type == "pwa-chrome"
        end,
        buffer = function()
            return buf
        end,
        action = function()
            if not is_win_set_up then
                setup.setup_win_options(api.nvim_get_current_win())
                is_win_set_up = true
            end
            require("dap-js.render").render_catalog(buf, xhr, xhr_enabled)
        end,
    })

    return true
end

api.nvim_create_autocmd("SessionWritePre", {
    callback = function()
        vim.g.DapJSXHR = json.encode(xhr)
        vim.g.DapJSXHREnabled = json.encode(xhr_enabled)
        vim.g.DapJSCatalog = json.encode(require("dap-js.catalog"))
    end,
})

api.nvim_create_autocmd("SessionLoadPost", {
    callback = function()
        local catalog = require("dap-js.catalog")
        local saved_catalog = json.decode(vim.g.DapJSCatalog or "{}") or {}
        if saved_catalog then
            for i, custom in ipairs(catalog) do
                if saved_catalog[i] then
                    for j, bp in ipairs(custom.breakpoints) do
                        local saved_enabled = saved_catalog[i].breakpoints[j]
                        if saved_enabled ~= nil then
                            bp.enabled = saved_enabled.enabled
                        end
                    end
                end
            end
        end

        local saved_xhr = json.decode(vim.g.DapJSXHR or "{}")
        if saved_xhr then
            xhr = saved_xhr
        end
        offset = #xhr + 1
        local saved_xhr_enabled = json.decode(vim.g.DapJSXHREnabled or "true")
        if saved_xhr_enabled ~= nil then
            xhr_enabled = saved_xhr_enabled
        end

        for _, b in ipairs(api.nvim_list_bufs()) do
            local name = api.nvim_buf_get_name(b)

            local instrumentation = require("dap-js.instrumentation")

            if name == instrumentation.name then
                api.nvim_buf_delete(b, { force = true })

                break
            end
        end
    end,
})
