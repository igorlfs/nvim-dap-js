---@class dapjs.KeymapFun
---@field fun (fun(buf: integer): nil)
---@field desc string

---@class dapjs.IconConfigPartial : dapjs.IconConfig, {}

---@class dapjs.InstrumentationKeymapsConfigPartial : dapjs.InstrumentationKeymapsConfig, {}

---@class dapjs.ExcludedCallersKeymapsConfigPartial : dapjs.ExcludedCallersKeymapsConfig, {}

---@class dapjs.InstrumentationViewConfigPartial : dapjs.ViewConfig<dapjs.InstrumentationKeymapsConfig>, {}
---@field keymaps dapjs.InstrumentationKeymapsConfigPartial

---@class dapjs.ExcludedCallersViewConfigPartial : dapjs.ViewConfig<dapjs.ExcludedCallersKeymapsConfig>, {}
---@field keymaps dapjs.ExcludedCallersKeymapsConfigPartial

---@class dapjs.ViewsConfigPartial : {}
---@field instrumentation dapjs.InstrumentationViewConfigPartial
---@field excluded_callers dapjs.ExcludedCallersViewConfigPartial

---@class dapjs.Config : {}
---@field icons dapjs.IconConfigPartial
---@field views dapjs.ViewsConfigPartial
