local M = {}

local update_excluded_callers = function()
    coroutine.wrap(function()
        local callers = require("dap-view.state").excluded_callers

        local sessions = require("dap").sessions()

        for _, session in pairs(require("dap-js.util").fold_sessions(sessions, {})) do
            if
                vim.tbl_contains({ "pwa-node", "pwa-chrome" }, session.config.type)
                and session.initialized
                and not session.term_buf
            then
                local err, _ = session:request("setExcludedCallers", { callers = callers })

                if err then
                    vim.notify(string.format("Error setting excluded callers: %s", tostring(err)))
                end
            end
        end
    end)()
end

---@param caller dapview.Caller
local jump_to_buf_from_caller = function(caller)
    local src_name = caller.source.name

    if src_name then
        require("dap-view.views.util").jump_to_location(src_name, caller.line, caller.column)
    else
        vim.notify("No source found")
    end
end

M.clear = function()
    require("dap-view.state").excluded_callers = {}

    update_excluded_callers()

    -- The criteria for showing the view just broke
    -- TODO Another instance where refusing a conditonal default_section would be useful
    require("dap-view").jump_to_view(require("dap-view.setup").config.winbar.default_section)
end

---@param line integer
---@param buf integer
M.remove = function(line, buf)
    local callers = require("dap-view.state").excluded_callers

    table.remove(callers, line)

    update_excluded_callers()

    if vim.tbl_isempty(callers) then
        require("dap-view").jump_to_view(require("dap-view.setup").config.winbar.default_section)
    else
        require("dap-js.excluded-callers.render").render(buf)
    end
end

---@param line integer
M.jump_to_caller = function(line)
    local callers = require("dap-view.state").excluded_callers

    jump_to_buf_from_caller(callers[line].caller)
end

---@param line integer
M.jump_to_target = function(line)
    local callers = require("dap-view.state").excluded_callers

    jump_to_buf_from_caller(callers[line].target)
end

return M
