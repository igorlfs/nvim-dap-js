---@alias dapjs.RequestStatus "pending"|"done"

---@class dapjs.BaseRequest
---@field line integer
---@field timestamp number
---@field url string
---@field id string
---@field started_at number

---@class dapjs.PendingRequestContent
---@field method dapjs.Method
---@field path string
---@field host string
---@field extmark_id? integer

---@class dapjs.PendingRequest : dapjs.BaseRequest
---@field status "pending"
---@field content dapjs.PendingRequestContent

---@class dapjs.ReceivedResponseContent : dapjs.PendingRequestContent
---@field status integer

---@class dapjs.ReceivedRequest : dapjs.BaseRequest
---@field status "received"
---@field mime_type string
---@field content dapjs.ReceivedResponseContent

---@class dapjs.FinishedRequest : dapjs.ReceivedRequest
---@field status "finished"

---@class dapjs.UnknownRequest : dapjs.BaseRequest
---@field status "unknown"
---@field content dapjs.PendingRequestContent

---@class dapjs.FailedRequestContent : dapjs.PendingRequestContent
---@field error_text string

---@class dapjs.FailedRequest : dapjs.BaseRequest
---@field status "failed"
---@field content dapjs.FailedRequestContent

---@alias dapjs.Request
--- | dapjs.PendingRequest
--- | dapjs.ReceivedRequest
--- | dapjs.FinishedRequest
--- | dapjs.UnknownRequest
--- | dapjs.FailedRequest

---@class dapjs.NetworkState : dapjs.ViewState
---@field requests table<integer,table<string,dapjs.Request>>
---@field requests_by_line dapjs.Request[]
---@field dirty boolean
---@field last_seen_session_id? integer
---@field response_bodies table<string,string>
---@field reset? boolean True when all sessions finish: a new session can then wipe all data that before it

---@type dapjs.NetworkState
return {
    requests = {},
    requests_by_line = {},
    dirty = false,
    last_seen_session_id = nil,
    response_bodies = {},
}
