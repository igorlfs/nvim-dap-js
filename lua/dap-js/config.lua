local M = {}

---@alias dapjs.KeymapConfig string|string[]

---@alias dapjs.InstrumentationActions "toggle" | "insert" | "remove" | "update"

---@class dapjs.InstrumentationKeymapsConfig
---@field toggle dapjs.KeymapConfig
---@field insert dapjs.KeymapConfig
---@field remove dapjs.KeymapConfig
---@field update dapjs.KeymapConfig

---@alias dapjs.ExludedCallersActions "clear" | "remove" | "jump_to_caller" | "jump_to_target"

---@class dapjs.ExludedCallersKeymapsConfig
---@field clear dapjs.KeymapConfig
---@field remove dapjs.KeymapConfig
---@field jump_to_caller dapjs.KeymapConfig
---@field jump_to_target dapjs.KeymapConfig

---@generic T : table<string,dapjs.KeymapConfig>
---@class dapjs.ViewConfig
---@field label string|fun(width: integer, current: string): string
---@field trigger string
---@field keymaps T

---@alias dapjs.InstrumentationViewConfig dapjs.ViewConfig<dapjs.InstrumentationKeymapsConfig>

---@alias dapjs.ExcludedCallerViewConfig dapjs.ViewConfig<dapjs.ExludedCallersKeymapsConfig>

---@alias dapjs.Views "instrumentation" | "excluded-callers"

---@class dapjs.ViewsConfig
---@field instrumentation dapjs.InstrumentationViewConfig
---@field excluded_callers dapjs.ExcludedCallerViewConfig

---@class dapjs.IconConfig
---@field disabled string
---@field enabled string

---@class dapjs.ConfigStrict
---@field icons dapjs.IconConfig
---@field views dapjs.ViewsConfig

---@type dapjs.ConfigStrict
local default_config = {
    views = {
        instrumentation = {
            label = "Instrumentation",
            trigger = "I",
            keymaps = {
                toggle = "<CR>",
                insert = "i",
                remove = "d",
                update = "u",
            },
        },
        excluded_callers = {
            label = "Excluded Callers",
            trigger = "X",
            keymaps = {
                clear = "x",
                remove = "d",
                jump_to_caller = "o",
                jump_to_target = "i",
            },
        },
    },
    icons = {
        enabled = "",
        disabled = "",
    },
}

--TODO add a partial type for the config
---@type dapjs.ConfigStrict
M.config = vim.tbl_deep_extend("force", default_config, vim.g.dap_js or {})

require("dap-js.validate").validate(M.config)

return M
