local M = {}

local api = vim.api

---@type table<integer,boolean>
local autoscroll = {}

M.setup_autocmds = function()
    api.nvim_create_autocmd("CursorMoved", {
        pattern = require("dap-js.network").buf_name,
        callback = function(args)
            local win = args.win

            local cursor = api.nvim_win_get_cursor(win)

            local buf = api.nvim_win_get_buf(win)

            -- A more sophisticated logic could be employed...
            -- i.e., not being necessarily at the bottom
            autoscroll[win] = cursor[1] == api.nvim_buf_line_count(buf)
        end,
    })
end

M.setup_buf_attach_cb = function()
    local state = require("dap-js.network.state")
    local buf = assert(state.buf)

    api.nvim_buf_attach(buf, false, {
        on_lines = function()
            -- The nice thing about this solution is that, in theory, it's robust in a multi window setup
            local wins = require("dap-js.util").find_wins_by_buf(buf)

            for _, win in ipairs(wins) do
                if autoscroll[win] then
                    -- We assume we're in the right buffer, because we just fetched it
                    -- But maybe this could run into races, given the schedule
                    vim.schedule(function()
                        if api.nvim_win_is_valid(win) then
                            api.nvim_win_set_cursor(win, { api.nvim_buf_line_count(buf), 0 })
                        end
                    end)
                end
            end
        end,
    })
end

return M
