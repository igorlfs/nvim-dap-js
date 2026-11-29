local M = {}

---@param config dapjs.ExcludedCallersViewConfig
M.setup = function(config)
    local api = vim.api

    local buf = api.nvim_create_buf(false, false)

    local keymaps = require("dap-js.excluded-callers.keymaps").keymaps
    local xcallers = require("dap-js.excluded-callers")

    local shared = require("dap-js.shared.setup")

    shared.set_buf(buf, xcallers.name, xcallers.ft, keymaps, config)

    -- There's no need to set up listeners (e.g., for switching sessions), this is handled by nvim-dap-view

    local is_win_set_up = false

    require("dap-view").register_view("xcallers", {
        keymap = config.trigger,
        label = config.label,
        cond = function(session)
            local excluded_callers = require("dap-view.state").excluded_callers

            return session
                and vim.tbl_contains({ "pwa-chrome", "pwa-node" }, session.config.type)
                and #excluded_callers > 0
        end,
        buffer = function()
            if not api.nvim_buf_is_valid(buf) then
                buf = api.nvim_create_buf(false, false)
                shared.set_buf(buf, xcallers.name, xcallers.ft, keymaps, config)
                is_win_set_up = false
            end

            return buf
        end,
        action = function()
            if not is_win_set_up then
                shared.find_wins_and_set_win_options(buf)
                is_win_set_up = true
            end

            require("dap-js.excluded-callers.render").render(buf)
        end,
    })

    ---This seems to handle `:bd` and `:bw` cleanly
    api.nvim_create_autocmd("BufUnload", {
        pattern = xcallers.name,
        callback = function()
            vim.schedule(function()
                if api.nvim_buf_is_valid(buf) then
                    api.nvim_buf_delete(buf, { force = true })
                end
            end)
        end,
    })
end

return M
