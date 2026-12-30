local M = {}

local api = vim.api

local new_throttler = function()
    local state = require("dap-js.network.state")

    return require("dap-js.network.util").setInterval(100, function()
        local session = require("dap").session()

        -- If a session from another adapter is focused, we can draw the last seen js-debug session
        if session == nil then
            -- Early return if there's no ongoing session
            -- We can't receive new updates for ongoing or new requests
            -- And bumping the time for ongoing requests is pointless
            return
        end

        -- The focused session may be a root session, which never has requests
        local session_id = require("dap-js.network.util").view_session_id(session)

        if session_id == nil then
            return
        end

        local render = require("dap-js.network.render")
        -- We always bump the timers, even if we won't render. This keeps the implementation "simpler"
        -- An alternative and likely more perfomatic approach would be to store the last instant
        -- where things were rendered and apply _that_ delta to the timestamps
        -- I don't think there's a strong argument for worrying about that now
        local marks = render.bump_timers(session_id)

        vim.schedule(function()
            if state.buf and api.nvim_buf_is_valid(state.buf) then
                if state.dirty then
                    render.render(session_id)
                    state.dirty = false
                end

                -- Must happen after rendering to avoid drawing an extmark for an out of bounds line
                -- Perhaps keeping this seperate of the "dirty" state is a bit misleading, but we get some
                -- perf by only having to draw the extmarks
                render.render_extmarks(marks, session_id)
            end
        end)
    end)
end

---@param config dapjs.NetworkViewConfig
M.setup = function(config)
    local network = require("dap-js.network")
    local state = require("dap-js.network.state")

    require("dap-js.network.listeners").setup_listeners()

    local throttler = new_throttler()

    ---@param session? dap.Session
    local has_requests = function(session)
        local id = require("dap-js.network.util").view_session_id(session)
        return id ~= nil and not vim.tbl_isempty(state.requests[id] or {})
    end

    require("dap-js.network.scroll").setup_autocmds()

    local buf_cb = function()
        require("dap-js.network.scroll").setup_buf_attach_cb()
        require("dap-js.network.util").clearInterval(throttler)
        throttler = new_throttler()
    end

    require("dap-js.shared.setup").register_view(network, config, has_requests, buf_cb)
end

return M
