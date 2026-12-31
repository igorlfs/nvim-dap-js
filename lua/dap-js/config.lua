local M = {}

---@alias dapjs.KeymapConfig string|string[]

---@alias dapjs.InstrumentationActions "toggle" | "insert" | "remove" | "update"

---@class dapjs.InstrumentationKeymapsConfig
---@field toggle dapjs.KeymapConfig
---@field insert dapjs.KeymapConfig
---@field remove dapjs.KeymapConfig
---@field update dapjs.KeymapConfig

---@alias dapjs.ExcludedCallersActions "clear" | "remove" | "jump_to_caller" | "jump_to_target"

---@class dapjs.ExcludedCallersKeymapsConfig
---@field clear dapjs.KeymapConfig
---@field remove dapjs.KeymapConfig
---@field jump_to_caller dapjs.KeymapConfig
---@field jump_to_target dapjs.KeymapConfig

---@alias dapjs.NetworkActions "clear"

---@class dapjs.NetworkKeymapsConfig
---@field clear dapjs.KeymapConfig
---@field copy_url dapjs.KeymapConfig
---@field replay dapjs.KeymapConfig
---@field open_response_body dapjs.KeymapConfig
---@field to_curl dapjs.KeymapConfig

---@generic T : table<string,dapjs.KeymapConfig>
---@class dapjs.ViewConfig
---@field label string|fun(width: integer, current: string): string
---@field trigger string
---@field keymaps T

---@alias dapjs.InstrumentationViewConfig dapjs.ViewConfig<dapjs.InstrumentationKeymapsConfig>

---@alias dapjs.ExcludedCallersViewConfig dapjs.ViewConfig<dapjs.ExcludedCallersKeymapsConfig>

---@alias dapjs.NetworkViewConfig dapjs.ViewConfig<dapjs.NetworkKeymapsConfig>

---@alias dapjs.Views "instrumentation" | "excluded-callers" | "network"

---@class dapjs.ViewsConfig
---@field instrumentation dapjs.InstrumentationViewConfig
---@field excluded_callers dapjs.ExcludedCallersViewConfig
---@field network dapjs.NetworkViewConfig

---@class dapjs.IconConfig
---@field disabled string
---@field enabled string
---@field pending string
---@field finished string
---@field unknown string
---@field error string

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
        network = {
            label = "Network",
            trigger = "M",
            keymaps = {
                clear = "x",
                copy_url = "c",
                replay = "r",
                open_response_body = "o",
                to_curl = "<CR>",
            },
        },
    },
    icons = {
        enabled = " ",
        disabled = " ",
        pending = " ",
        finished = " ",
        unknown = " ",
        error = " ",
    },
}

---@type dapjs.ConfigStrict
M.config = vim.tbl_deep_extend("force", default_config, vim.g.dap_js or {})

require("dap-js.validate").validate(M.config)

return M
