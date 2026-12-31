---@alias dapjs.Headers table<string,string>

---@class dapjs.RequestState
---@field line integer
---@field extmark_id? integer
---@field started_at number

---@class dapjs.BareRequest
---@field method dapjs.Method
---@field path string
---@field host string
---@field url string
---@field headers dapjs.Headers
---@field post_data_entries? dapjs.PostDataEntry[]

---@class dapjs.Response
---@field headers dapjs.Headers
---@field status integer

---@class dapjs.BaseRequest
---@field id string
---@field timestamp number Set at the start and the end to calculate the total time
---@field request dapjs.BareRequest

---@class dapjs.PendingRequestState : dapjs.RequestState
---@field status "pending"

---@class dapjs.PendingRequest : dapjs.BaseRequest
---@field state dapjs.PendingRequestState

---@class dapjs.ReceivedResponseState : dapjs.RequestState
---@field status "received"

---@class dapjs.ReceivedRequest : dapjs.BaseRequest
---@field state dapjs.ReceivedResponseState
---@field response dapjs.Response

---@class dapjs.LoadingFinishedState : dapjs.ReceivedResponseState
---@field status "finished"

---@class dapjs.LoadingFinishedRequest : dapjs.ReceivedRequest
---@field state dapjs.LoadingFinishedState

---@class dapjs.UnknownState : dapjs.RequestState
---@field status "unknown"

---@class dapjs.UnknownRequest : dapjs.BaseRequest
---@field state dapjs.UnknownState

---@class dapjs.FailedState : dapjs.ReceivedResponseState
---@field status "failed"

---@class dapjs.Failure
---@field error_text string
---@field blocked_reason? string
---@field cors_error_status? {cors_error: string}

---@class dapjs.LoadingFailedRequest : dapjs.ReceivedRequest
---@field state dapjs.FailedState
---@field failure dapjs.Failure

---@alias dapjs.Request
--- | dapjs.PendingRequest
--- | dapjs.ReceivedRequest
--- | dapjs.LoadingFinishedRequest
--- | dapjs.UnknownRequest
--- | dapjs.LoadingFailedRequest

---@class dapjs.NetworkState : dapjs.ViewState
---@field requests table<integer,table<string,dapjs.Request>>
---@field requests_by_line dapjs.Request[]
---@field dirty boolean
---@field last_seen_session_id? integer
---@field response_bodies table<string,{body: string, binary: boolean}>
---@field curls table<string,string>
---@field reset? boolean True when all sessions finish: a new session can then wipe all data that before it

---@type dapjs.NetworkState
return {
    requests = {},
    requests_by_line = {},
    dirty = false,
    last_seen_session_id = nil,
    response_bodies = {},
    curls = {},
}
