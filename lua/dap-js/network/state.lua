---@alias dapjs.RequestStatus "pending"|"done"

---@class dapjs.BaseRequest
---@field line integer
---@field timestamp number

---@class dapjs.PendingRequestContent
---@field method dapjs.Method
---@field path string
---@field host string
---@field extmark_id? integer
---@field time number

---@class dapjs.PendingRequest : dapjs.BaseRequest
---@field status "pending"
---@field content dapjs.PendingRequestContent

---@class dapjs.ReceivedRequestContent : dapjs.PendingRequestContent
---@field status integer

---@class dapjs.ReceivedRequest : dapjs.BaseRequest
---@field status "received"
---@field content dapjs.ReceivedRequestContent

---@class dapjs.FinishedRequest : dapjs.BaseRequest
---@field status "finished"
---@field content dapjs.ReceivedRequestContent

---@alias dapjs.Request dapjs.PendingRequest|dapjs.ReceivedRequest|dapjs.FinishedRequest

---@class dapjs.NetworkState
---@field requests table<string,dapjs.Request>
---@field buf? integer
---@field dirty boolean

---@type dapjs.NetworkState
return {
    requests = {},
    dirty = false,
}
