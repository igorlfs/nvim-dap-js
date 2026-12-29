local M = {}

---@param session dap.Session
local init_listener = function(session)
    if session.parent then
        coroutine.wrap(function()
            -- VSCode also enables this unconditionally
            session:request("enableNetworking", { mirrorEvents = require("dap-js.network").events })
        end)()
    end
end

local quit_listener = function()
    local state = require("dap-js.network.state")

    for _, req in pairs(state.requests) do
        if vim.tbl_contains({ "pending", "received" }, req.status) then
            req.status = "unknown"
        end
    end

    if state.buf and vim.api.nvim_buf_is_valid(state.buf) then
        require("dap-js.network.render").render()
    end
end

M.setup_listeners = function()
    local dap = require("dap")
    local plugin_id = require("dap-js.globals").PLUGIN_ID
    local state = require("dap-js.network.state")

    dap.listeners.after.launch[plugin_id] = init_listener
    dap.listeners.after.attach[plugin_id] = init_listener

    dap.listeners.after.event_networkEvent[plugin_id] = function(_, payload)
        local data = payload.data

        state.dirty = true

        if payload.event == "requestWillBeSent" then
            -- Redirects may fire a second `requestWillBeSent`
            -- Guard by reassigning to the original line
            -- Else we may have multiple requests assigned to the same line, which cause a bunch of errors
            local line = state.requests[data.requestId] and state.requests[data.requestId].line
                or vim.tbl_count(state.requests)
            local request = data.request
            local parsed = assert(vim.uri.parse(request.url))

            state.requests[data.requestId] = {
                line = line,
                status = "pending",
                timestamp = data.timestamp,
                content = {
                    method = request.method,
                    time = 0,
                    path = parsed.path,
                    -- It's not possible to extract the host for some URIs, e.g., `data:image`
                    host = parsed.host or request.url,
                },
            }
        -- There's also "responseReceivedExtraInfo", but I don't think it adds anything?
        elseif payload.event == "responseReceived" then
            if state.requests[data.requestId] then
                state.requests[data.requestId].status = "received"
                state.requests[data.requestId].content.status = data.response.status
            end
        elseif payload.event == "loadingFinished" then
            if state.requests[data.requestId] then
                local req = state.requests[data.requestId]

                state.requests[data.requestId].status = "finished"
                state.requests[data.requestId].timestamp = data.timestamp - req.timestamp
            end
        elseif payload.event == "loadingFailed" then
            if state.requests[data.requestId] then
                local req = state.requests[data.requestId]

                state.requests[data.requestId].status = "failed"
                state.requests[data.requestId].timestamp = data.timestamp - req.timestamp
                state.requests[data.requestId].content.error_text = data.errorText
            end
        end
    end

    dap.listeners.after.event_terminated[plugin_id] = quit_listener
    dap.listeners.after.disconnect[plugin_id] = quit_listener
end

return M
