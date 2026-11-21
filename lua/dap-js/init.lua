local api = vim.api
local json = vim.json

local buf = api.nvim_create_buf(false, false)

local BUF_NAME = "dap-js://Event Listener Breakpoints"

local offset = 1

---@class dapjs.XHRBreakpoint
---@field value string
---@field enabled boolean

---@type dapjs.XHRBreakpoint[]
local xhr = {}
local xhr_enabled = true

local dv = require("dap-view.config").config

---@class dapjs.IconConfig
---@field disabled string
---@field enabled string

---@class dapjs.KeymapsConfig
---@field toggle string|string[]
---@field insert string|string[]

---@class dapjs.Config
---@field icons dapjs.IconConfig
---@field keymaps dapjs.KeymapsConfig

---@type dapjs.Config
vim.g.dap_js = {
    icons = {
        enabled = dv.icons.enabled,
        disabled = dv.icons.disabled,
    },
    keymaps = {
        toggle = "<CR>",
        insert = "i",
        remove = "d",
        update = "u",
    },
}

local is_buf_set_up = false

---@param win integer
local setup_buf_options = function(win)
    local w = vim.wo[win][0]
    w.scrolloff = 99
    w.wrap = false
    w.number = false
    w.relativenumber = false
    w.cursorlineopt = "line"
    w.cursorline = true
    w.statuscolumn = ""
    w.foldcolumn = "0"
    w.winfixbuf = true

    local b = vim.bo[buf]
    b.buftype = "nofile"
    b.swapfile = false
    b.modifiable = false
    b.filetype = "dap-view-instrumentation"
end

local setup_keymaps = function()
    local actions = require("dap-js.actions")

    local at_cursor = require("dap-js.util").at_cursor

    ---@type table<string, {fun: (fun(): nil), desc:string }>
    local keys_to_actions = {
        toggle = {
            fun = function()
                xhr_enabled = at_cursor(
                    actions.toggle,
                    api.nvim_get_current_win(),
                    buf,
                    { offset = offset, xhr = xhr, xhr_enabled = xhr_enabled }
                )
            end,
            desc = "toggle breakpoint",
        },
        insert = {
            fun = function()
                offset = actions.insert(xhr, buf, { offset = offset, xhr = xhr, xhr_enabled = xhr_enabled })
            end,
            desc = "insert XHR breakpoint",
        },
        remove = {
            fun = function()
                offset, xhr, xhr_enabled = unpack(
                    at_cursor(
                        actions.remove,
                        api.nvim_get_current_win(),
                        buf,
                        { offset = offset, xhr = xhr, xhr_enabled = xhr_enabled }
                    )
                )
            end,
            desc = "remove XHR breakpoint",
        },
        update = {
            fun = function()
                xhr = at_cursor(
                    actions.update,
                    api.nvim_get_current_win(),
                    buf,
                    { offset = offset, xhr = xhr, xhr_enabled = xhr_enabled }
                )
            end,
            desc = "update XHR breakpoint",
        },
    }

    for k, keys in pairs(vim.g.dap_js.keymaps) do
        local action = keys_to_actions[k]

        if type(keys) == "string" then
            keys = { keys }
        end

        for _, lhs in ipairs(keys) do
            vim.keymap.set("n", lhs, action.fun, { nowait = true, desc = action.desc, buf = buf })
        end
    end
end

local setup_listeners = function()
    local dap = require("dap")

    local util = require("dap-js.util")
    local ids = util.enabled_ids

    dap.listeners.after.configurationDone["dap-js"] = function(session)
        if session.config.type == "pwa-chrome" then
            session:request("setCustomBreakpoints", { ids = ids(), xhr = util.enabled_xhr(xhr) })
        end
    end

    dap.listeners.on_session["dap-js"] = function(_, new)
        if new and new.config.type == "pwa-chrome" and new.initialized then
            new:request("setCustomBreakpoints", { ids = ids(), xhr = util.enabled_xhr(xhr) })
        end
    end
end

require("dap-view").register_view("instrumentation", {
    keymap = "X",
    label = "Browser",
    cond = function(session)
        return session and session.config.type == "pwa-chrome"
    end,
    buffer = function()
        return buf
    end,
    action = function()
        if is_buf_set_up == false then
            api.nvim_buf_set_name(buf, BUF_NAME)
            setup_buf_options(api.nvim_get_current_win())
            setup_keymaps()
            setup_listeners()
        end
        require("dap-js.render").render_catalog(buf, xhr, xhr_enabled)
    end,
})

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

            if name == BUF_NAME then
                api.nvim_buf_delete(b, { force = true })

                break
            end
        end
    end,
})
