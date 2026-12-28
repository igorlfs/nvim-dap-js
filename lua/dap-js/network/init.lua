---@class dapjs.NetworkView : dapjs.View
---@field events string[]

---@type dapjs.NetworkView
return {
    events = {
        "requestWillBeSent",
        "responseReceived",
        "responseReceivedExtraInfo",
        "loadingFailed",
        "loadingFinished",
    },
    view_name = "network",
    buf_name = "dap-js://network",
    ft = "dap-js-network",
}
