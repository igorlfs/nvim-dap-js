local M = {}

---@param config dapjs.NetworkViewConfig
M.setup = function(config)
    local network = require("dap-js.network")
    local state = require("dap-js.network.state")

    local api = vim.api

    local keymaps = require("dap-js.network.keymaps")

    local shared = require("dap-js.shared.setup")

    local buf = shared.set_buf(network.name, network.ft, keymaps, config)

    state.buf = buf

    require("dap-js.network.listeners").setup_listeners()

    local t = require("dap-js.network.util")

    local new_throttler = function()
        return t.setInterval(100, function()
            local render = require("dap-js.network.render")
            -- We always bump the timers, even if we won't render. This keeps the implementation "simpler"
            -- An alternative and likely more perfomatic approach would be to store the last instant
            -- where things were rendered and apply _that_ delta to the timestamps
            -- I don't think there's a strong argument for worrying about that now
            local marks = render.bump_timers()

            vim.schedule(function()
                if state.buf and api.nvim_buf_is_valid(state.buf) then
                    if state.dirty then
                        render.render()
                        state.dirty = false
                    end

                    -- Must happen after rendering to avoid drawing an extmark for an out of bounds line
                    -- Perhaps keeping this seperate of the "dirty" state is a bit misleading, but we get some
                    -- perf by only having to draw the extmarks
                    render.render_extmarks(marks)
                end
            end)
        end)
    end

    local throttler = new_throttler()

    local is_win_set_up = false

    -- TODO clean this up
    require("dap-view").register_view("network", {
        keymap = config.trigger,
        label = config.label,
        cond = function()
            return not vim.tbl_isempty(state.requests)
        end,
        buffer = function()
            if not api.nvim_buf_is_valid(buf) then
                t.clearInterval(throttler)
                buf = shared.set_buf(network.name, network.ft, keymaps, config)
                state.buf = buf
                throttler = new_throttler()
                is_win_set_up = false
            end

            return buf
        end,
        action = function()
            if not is_win_set_up then
                shared.find_wins_and_set_win_options(buf)
                is_win_set_up = true
            end

            require("dap-js.network.render").render()
        end,
    })
end

return M
