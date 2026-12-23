local M = {}

local api = vim.api
local async = vim.async

---@param data dapjs.RequestWillBeSentData
local handle_request_will_be_sent = function(data)
    local state = require("dap-js.network.state")
    local buf = state.buf

    local request = data.request

    local parsed = assert(vim.uri.parse(request.url))

    local line = vim.tbl_count(state.requests)

    -- if buf and line > api.nvim_buf_line_count(buf) then
    --     require("dap-js.network.render").render()
    -- end

    local ns = require("dap-js.globals").NAMESPACE
    -- vim.print("bar")

    local id = nil
    -- local id = buf and api.nvim_buf_set_extmark(buf, ns, line, -1, {}) or nil

    -- vim.print("foo")

    -- TODO should cleanup on session exit or whatever
    local timer = require("dap-js.network.util").setInterval(100, function()
        local req = state.requests[data.requestId]

        req.content.time = req.content.time + 0.1

        --- Must schedule to avoid error with calling `nvim_buf_set_extmark` from fast context
        vim.schedule(function()
            local hl = "NvimDapViewVirtualTextUpdated"
            local virt_text = { string.format("%.1fs", req.content.time), hl }

            buf = state.buf

            if buf and api.nvim_buf_is_valid(state.buf) then
                line = vim.tbl_count(state.requests)

                -- if line <= api.nvim_buf_line_count(buf) then
                -- id = api.nvim_buf_set_extmark(buf, ns, line, -1, {
                --     id = id,
                --     virt_text = { virt_text },
                --     hl_mode = "combine",
                -- })
                -- end
            end
        end)
    end)

    state.requests[data.requestId] = {
        line = line,
        status = "pending",
        timer = timer,
        timestamp = data.timestamp,
        content = {
            method = request.method,
            extmark_id = id,
            time = 0,
            path = parsed.path,
            host = parsed.host,
        },
    }

    if buf and api.nvim_buf_is_valid(buf) then
        require("dap-js.network.render").render_request(buf, state.requests[data.requestId])
    end
end

---@param session dap.Session
local init_listener = function(session)
    if session.parent then
        coroutine.wrap(function()
            -- VSCode also enables this unconditionally
            session:request("enableNetworking", { mirrorEvents = require("dap-js.network").events })
        end)()
        local state = require("dap-js.network.state")
        state.throttler:start(100, 100, function()
            vim.schedule(function()
                if state.buf and api.nvim_buf_is_valid(state.buf) then
                    require("dap-js.network.render").render()
                end
            end)
            -- local task = async.run(function()
            --     state.semaphore:with(function()
            --         local buf = state.buf
            --
            --         -- vim.print(#state.req_queue)
            --         vim.schedule(function()
            --             for _, payload in pairs(state.req_queue) do
            --             end
            --
            --             state.req_queue = {}
            --         end)
            --
            --         return state.req_queue
            --     end)
            --     return state.req_queue
            -- end)
            -- vim.schedule(function()
            --     task:wait()
            -- end)
        end)
    end
end

M.setup_listeners = function()
    local dap = require("dap")
    local pluginId = require("dap-js.globals").PLUGIN_ID
    local state = require("dap-js.network.state")

    dap.listeners.after.launch[pluginId] = init_listener
    dap.listeners.after.attach[pluginId] = init_listener

    dap.listeners.after.event_networkEvent[pluginId] = function(_, payload)
        -- local task = async.run(function()
        --     state.semaphore:with(function()
        --         state.dirty = true
        --     end)
        -- end)
        --
        -- task:wait()

        local data = payload.data

        if payload.event == "requestWillBeSent" then
            -- handle_request_will_be_sent(payload.data)

            local line = vim.tbl_count(state.requests)
            local request = data.request
            local parsed = assert(vim.uri.parse(request.url))

            state.requests[data.requestId] = {
                line = line,
                status = "pending",
                -- timer = timer,
                timestamp = data.timestamp,
                content = {
                    method = request.method,
                    -- extmark_id = id,
                    time = 0,
                    path = parsed.path,
                    host = parsed.host,
                },
            }
        elseif payload.event == "responseReceived" then
            if state.requests[data.requestId] then
                state.requests[data.requestId].status = "received"
                state.requests[data.requestId].content.status = data.response.status

                -- if buf and api.nvim_buf_is_valid(buf) then
                --     require("dap-js.network.render").render_request(
                --         buf,
                --         state.requests[data.requestId]
                --     )
                -- end
            end
        elseif payload.event == "loadingFinished" then
            if state.requests[data.requestId] then
                -- if not state.requests[data.requestId].timer:is_closing() then
                --     require("dap-js.network.util").clearInterval(state.requests[data.requestId].timer)
                -- end

                local req = state.requests[data.requestId]

                state.requests[data.requestId].status = "finished"
                state.requests[data.requestId].timestamp = data.timestamp - req.timestamp

                -- if buf and api.nvim_buf_is_valid(buf) then
                --     require("dap-js.network.render").render_request(
                --         buf,
                --         state.requests[data.requestId]
                --     )
                -- end
            end
        end
        -- TODO test with chrome
        -- TODO responseReceivedExtraInfo
        -- TODO loadingFailed
        -- local task = async.run(function()
        --     state.semaphore:with(function()
        --         state.req_queue[#state.req_queue + 1] = payload
        --         return state.req_queue
        --     end)
        --     return state.req_queue
        -- end)
        --
        -- task:wait()
    end

    -- TODO cleanup on session exit or whatever
end

return M
