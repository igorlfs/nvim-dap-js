---@class dapjs.XHRBreakpoint
---@field value string
---@field enabled boolean

---@class dapjs.InstrumentationState : dapjs.ViewState
---@field xhr dapjs.XHRBreakpoint[]
---@field xhr_enabled boolean
---@field catalog dapjs.CustomBreakpointGroup

---@type dapjs.InstrumentationState
return {
    xhr_enabled = true,
    xhr = {},
    catalog = require("dap-js.instrumentation.resources").catalog,
}
