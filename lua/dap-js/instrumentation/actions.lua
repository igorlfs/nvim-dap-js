local M = {}

local update_breakpoints = function()
    coroutine.wrap(function()
        local util = require("dap-js.instrumentation.util")

        local ids = util.enabled_ids()
        local xhr = util.enabled_xhr()

        local sessions = require("dap").sessions()

        for _, session in pairs(require("dap-js.util").fold_sessions(sessions, {})) do
            if session.config.type == "pwa-chrome" and session.initialized then
                local err, _ = session:request("setCustomBreakpoints", { ids = ids, xhr = xhr })

                if err then
                    vim.notify(string.format("Error setting custom breakpoints: %s", tostring(err)))
                end
            end
        end
    end)()
end

---@param buf integer
M.insert = function(buf)
    local state = require("dap-js.instrumentation.state")

    vim.ui.input({ prompt = "Break when URL contains: " }, function(input)
        if input then
            ---@type string[]
            local existing = {}
            for _, x in ipairs(state.xhr) do
                existing[#existing + 1] = x.value
            end

            if vim.tbl_contains(existing, input) then
                return
            end

            state.xhr[#state.xhr + 1] = { value = input, enabled = true }

            update_breakpoints()

            require("dap-js.instrumentation.render").render_catalog(buf)
        end
    end)
end

---@param line integer
---@param buf integer
M.remove = function(line, buf)
    local state = require("dap-js.instrumentation.state")

    if line == 1 or line > #state.xhr + 1 then
        return
    end

    local item = state.xhr[line - 1]

    state.xhr = vim.tbl_filter(
        ---@param x dapjs.XHRBreakpoint
        function(x)
            return x.value ~= item.value
        end,
        state.xhr
    )

    state.xhr_enabled = vim.iter(state.xhr):all(
        ---@param x dapjs.XHRBreakpoint
        function(x)
            return x.enabled
        end
    )

    update_breakpoints()

    require("dap-js.instrumentation.render").render_catalog(buf)
end

---@param line integer
---@param buf integer
M.update = function(line, buf)
    local state = require("dap-js.instrumentation.state")

    if line == 1 or line > #state.xhr + 1 then
        return
    end

    local index = line - 1
    local item = state.xhr[index]

    vim.ui.input({ prompt = "New value: ", default = item.value }, function(input)
        if input then
            local duplicate = false
            for i, x in ipairs(state.xhr) do
                if i ~= index and x.value == input then
                    duplicate = true
                    break
                end
            end

            if duplicate then
                vim.notify(string.format("'%s' already exists", input))
                return
            end

            state.xhr[index].value = input

            update_breakpoints()

            require("dap-js.instrumentation.render").render_catalog(buf)
        end
    end)
end

---@param line integer
---@param buf integer
M.toggle = function(line, buf)
    local state = require("dap-js.instrumentation.state")

    if line == 1 then
        state.xhr_enabled = not state.xhr_enabled

        for _, x in ipairs(state.xhr) do
            x.enabled = state.xhr_enabled
        end
    elseif line <= #state.xhr + 1 then
        state.xhr[line - 1].enabled = not state.xhr[line - 1].enabled

        state.xhr_enabled = vim.iter(state.xhr):all(
            ---@param x dapjs.XHRBreakpoint
            function(x)
                return x.enabled
            end
        )
    else
        local offset = #state.xhr

        local index = require("dap-js.instrumentation.util").catalog_index[line - offset - 1]

        if type(index) == "number" then
            state.catalog[index].enabled = not state.catalog[index].enabled

            for _, v in ipairs(state.catalog[index].breakpoints) do
                v.enabled = state.catalog[index].enabled
            end
        else
            ---@cast index [integer,integer]

            local i, j = unpack(index)

            state.catalog[i].breakpoints[j].enabled = not state.catalog[i].breakpoints[j].enabled

            state.catalog[i].enabled = vim.iter(state.catalog[i].breakpoints):all(
                ---@param v dapjs.CustomBreakpoint
                function(v)
                    return v.enabled
                end
            )
        end
    end

    update_breakpoints()

    require("dap-js.instrumentation.render").render_catalog(buf)
end

return M
