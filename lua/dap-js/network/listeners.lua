local M = {}

local api = vim.api

---@param session dap.Session
local init_listener = function(session)
    if vim.tbl_contains({ "pwa-node", "pwa-chrome" }, session.config.type) then
        local state = require("dap-js.network.state")

        if not session.parent then
            -- Forget the previously displayed session
            state.last_seen_session_id = nil

            -- Apparently node refuses to send the body multiple times, so we can't cleanup on buffer deletion
            -- The alternative is deleting when a new root session is created
            for k, _ in pairs(state.response_bodies) do
                state.response_bodies[k] = nil
            end

            for k, _ in pairs(state.curls) do
                state.curls[k] = nil
            end

            if state.reset then
                -- Clear requests from previous sessions
                for k, _ in pairs(state.requests) do
                    state.requests[k] = nil
                end
                local selected_view = require("dap-view.state").current_section
                if selected_view == "network" then
                    require("dap-view").show_view(require("dap-view.setup").config.winbar.default_section)
                end
                state.reset = false
            end
        else
            coroutine.wrap(function()
                -- VSCode also enables this unconditionally
                session:request("enableNetworking", { mirrorEvents = require("dap-js.network").events })
            end)()

            session.on_close[require("dap-js.globals").PLUGIN_ID] = function(s)
                local ns = require("dap-js.globals").NAMESPACE

                vim.schedule(function()
                    local buf_is_valid = state.buf and api.nvim_buf_is_valid(state.buf)

                    for _, req in pairs(state.requests[s.id] or {}) do
                        if vim.tbl_contains({ "pending", "received" }, req.state.status) then
                            if buf_is_valid and req.state.extmark_id then
                                api.nvim_buf_del_extmark(state.buf, ns, req.state.extmark_id)
                            end

                            req.state.status = "unknown"
                        end
                    end

                    -- Only redraw if the closed session is the one being displayed
                    -- `render` sets the displayed session, so rendering a background session would hijack the view
                    local displayed = require("dap-js.network.util").view_session_id(require("dap").session())

                    if buf_is_valid and displayed == s.id then
                        require("dap-js.network.render").render(s.id)
                    end
                end)
            end
        end
    end
end

M.setup_listeners = function()
    local dap = require("dap")
    local plugin_id = require("dap-js.globals").PLUGIN_ID
    local state = require("dap-js.network.state")

    dap.listeners.after.launch[plugin_id] = init_listener
    dap.listeners.after.attach[plugin_id] = init_listener

    -- TODO could probably namespace all listeners per view (this would be annoying to debug)
    dap.listeners.on_session[plugin_id .. "-network"] = function(old, new)
        -- Root sessions can't store requests
        if new and new.parent and vim.tbl_contains({ "pwa-node", "pwa-chrome" }, new.config.type) then
            state.last_seen_session_id = new.id

            if state.buf and api.nvim_buf_is_valid(state.buf) then
                require("dap-js.network.render").render(new.id)
            end
        end
        if old and not new then
            state.reset = true
        end
    end

    dap.listeners.after.event_networkEvent[plugin_id] = function(session, payload)
        local data = payload.data

        local session_id = session.id
        local req_id = data.requestId

        if state.requests[session_id] == nil then
            state.requests[session_id] = {}
        end

        -- The first session that fires events assumes the role of the one being shown
        -- This is useful when no session has stopped yet
        if state.last_seen_session_id == nil then
            state.last_seen_session_id = session_id
        end

        local req = state.requests[session_id][req_id]

        state.dirty = true

        if payload.event == "requestWillBeSent" then
            -- Redirects may fire a second `requestWillBeSent`
            -- Guard by reassigning to the original line
            -- Else we may have multiple requests assigned to the same line, which cause a bunch of errors
            local line = req and req.state.line or vim.tbl_count(state.requests[session_id])
            local request = data.request
            local parsed = assert(vim.uri.parse(request.url))

            state.requests[session_id][req_id] = {
                id = req_id,
                timestamp = data.timestamp,
                state = {
                    status = "pending",
                    line = line,
                    started_at = vim.uv.hrtime(),
                },
                request = {
                    headers = request.headers,
                    url = request.url,
                    method = request.method,
                    path = parsed.path,
                    -- It's not possible to extract the host for some URIs, e.g., `data:image`
                    host = parsed.host or request.url,
                    post_data_entries = request.postDataEntries,
                },
            }
        -- There's also "responseReceivedExtraInfo", but I don't think it adds anything?
        elseif payload.event == "responseReceived" then
            if req then
                req.state.status = "received"
                req.response = {
                    headers = data.response.headers,
                    status = data.response.status,
                }
            end
        elseif payload.event == "loadingFinished" then
            if req then
                req.state.status = "finished"
                req.timestamp = data.timestamp - req.timestamp
            end
        elseif payload.event == "loadingFailed" then
            if req then
                req.state.status = "failed"
                req.timestamp = data.timestamp - req.timestamp
                req.failure = {
                    error_text = data.errorText,
                    blocked_reason = data.blockedReason,
                    cors_error_status = data.corsErrorStatus and {
                        cors_error = data.corsErrorStatus.corsError,
                    } or nil,
                }
            end
        end
    end
end

return M
