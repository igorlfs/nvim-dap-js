local M = {}

---@param config dapjs.NetworkViewConfig
M.setup = function(config)
    local network = require("dap-js.network")
    local state = require("dap-js.network.state")

    local api = vim.api

    local keymaps = require("dap-js.network.keymaps")

    local shared = require("dap-js.shared.setup")

    local buf = shared.set_buf(network.name, network.ft, keymaps, config, function()
        state.buf = nil
    end)

    state.buf = buf

    require("dap-js.network.listeners").setup_listeners()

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
                buf = shared.set_buf(network.name, network.ft, keymaps, config)
                state.buf = buf
                is_win_set_up = false
            end

            return buf
        end,
        action = function()
            if not is_win_set_up then
                shared.find_wins_and_set_win_options(buf)
                is_win_set_up = true
            end
            -- local task = vim.async.run(function()
            --     state.semaphore:with(function()
            --         if not is_win_set_up then
            --             shared.find_wins_and_set_win_options(buf)
            --             is_win_set_up = true
            --         end
            --
            --         require("dap-js.network.render").render()
            --
            --         return {}
            --     end)
            --
            --     return {}
            -- end)
            --
            -- task:wait()
        end,
    })

    -- api.nvim_create_autocmd("BufUnload", {
    --     pattern = network.name,
    --     callback = function()
    --         state.buf = nil
    --     end,
    -- })
end

return M
