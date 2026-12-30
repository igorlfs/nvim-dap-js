---@alias dapjs.NetworkEvent
--- | dapjs.RequestWillBeSentEvent
--- | dapjs.ResponseReceivedEvent
--- | dapjs.LoadingFinishedEvent
--- | dapjs.LoadingFailedEvent

---@class dapjs.NetworkEventData
---@field requestId string
---@field timestamp number

---@alias dapjs.Method "GET"|"POST"|"PUT"|"PATCH"|"HEAD"|"DELETE"|"OPTIONS"

---@class dapjs.RequestData
---@field method dapjs.Method
---@field url string

---@class dapjs.RequestWillBeSentData : dapjs.NetworkEventData
---@field request dapjs.RequestData

---@class dapjs.RequestWillBeSentEvent
---@field event "requestWillBeSent"
---@field data dapjs.RequestWillBeSentData

---@class dapjs.ResponseData
---@field status integer
---@field mimeType string

---@class dapjs.ResponseReceivedData : dapjs.NetworkEventData
---@field response dapjs.ResponseData

---@class dapjs.LoadingFailedData : dapjs.NetworkEventData
---@field errorText string

---@class dapjs.ResponseReceivedEvent
---@field event "responseReceived"
---@field data dapjs.ResponseReceivedData

---@class dapjs.LoadingFinishedEvent
---@field event "loadingFinished"
---@field data dapjs.NetworkEventData

---@class dapjs.LoadingFailedEvent
---@field event "loadingFailed"
---@field data dapjs.LoadingFailedData

---@class dap.listeners
---@field event_networkEvent table<string, dap.EventListener<dapjs.NetworkEvent>>
