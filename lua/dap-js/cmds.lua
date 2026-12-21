local M = {}

---@param source dap.Source
---@param session dap.Session
local open_win = function(source, session)
    local fname = string.format("dap-src://%d/%d/%s", session.id, source.sourceReference, source.path or "")
    local buf = vim.uri.to_buf(vim.uri.from_fname(fname))
    local switchbuf = require("dap-view.setup").config.switchbuf
    local win = require("dap-view.views.windows").get_win_respecting_switchbuf(switchbuf, buf)
    require("dap-js.util").switch_win(win, buf)
end

---@param fname string
M.pretty_source = function(fname)
    local dap = require("dap")
    local fmt = require("dap-view.util.fmt")

    local sessions = dap.sessions()
    local all_sessions = require("dap-js.util").fold_sessions(sessions, {})

    if vim.startswith(fname, "dap-src://") then
        local session_id, source_ref = fname:match("dap%-src://(%d+)/(%d+)/.*")
        session_id = tonumber(session_id)
        source_ref = tonumber(source_ref)

        local session = vim.tbl_filter(function(session) return session.id == session_id end, all_sessions)

        if vim.tbl_isempty(session) then
            vim.notify("Session not found")
            return
        end

        coroutine.wrap(function()
            local err, result =
                session[1]:request("prettyPrintSource", { source = { sourceReference = source_ref } })

            if err then
                vim.notify(string.format("Error making pretty print request: %s", fmt.dap_error(err)))
            end

            -- Session is not stopped, must open the file manually
            if result and not session[1].stopped_thread_id then
                open_win(result.source, session[1])
            end
        end)()
    else
        ---@type dap.Session[]
        local js_child_sessions = vim.tbl_filter(function(session)
            return vim.tbl_contains({ "pwa-node", "pwa-chrome" }, session.config.type)
                and session.parent
                and session.initialized
        end, all_sessions)

        if vim.tbl_isempty(js_child_sessions) then
            vim.notify("No ongoing JS debug session")
            return
        end

        coroutine.wrap(function()
            local current_session = dap.session()
            local current_result

            for _, session in ipairs(js_child_sessions) do
                local err, result =
                    session:request("prettyPrintSource", { source = { path = fname, sourceReference = 0 } })

                if err then
                    vim.notify(string.format("Error making pretty print request: %s", fmt.dap_error(err)))
                end

                if current_session and current_session.id == session.id and result then
                    current_result = result
                end
            end

            if current_session and not current_session.stopped_thread_id and current_result then
                open_win(current_result.source, current_session)
            end
        end)()
    end
end

return M
