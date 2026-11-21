local M = {}

---@param xhr dapjs.XHRBreakpoint[]
---@param buf integer
---@param opts {offset: integer, xhr_enabled: boolean}
---@return integer
M.insert = function(xhr, buf, opts)
    vim.ui.input({ prompt = "Break when URL contains: " }, function(input)
        if input then
            local existing = vim.iter(xhr):map(
                ---@param x dapjs.XHRBreakpoint
                function(x)
                    return x.value
                end
            )

            if vim.tbl_contains(existing, input) then
                return
            end

            xhr[#xhr + 1] = { value = input, enabled = true }

            opts.offset = opts.offset + 1

            require("dap-js.render").render_catalog(buf, xhr, opts.xhr_enabled)

            require("dap-js.control").update_breakpoints(xhr)
        end
    end)

    return opts.offset
end

---@param line integer
---@param buf integer
---@param opts {offset: integer, xhr: dapjs.XHRBreakpoint[], xhr_enabled: boolean}
---@return [integer, dapjs.XHRBreakpoint[], boolean]
M.remove = function(line, buf, opts)
    if line == 1 or line > opts.offset then
        return { opts.offset, opts.xhr, opts.xhr_enabled }
    end

    local item = opts.xhr[line - 1]

    opts.xhr = vim.tbl_filter(
        ---@param x dapjs.XHRBreakpoint
        function(x)
            return x.value ~= item.value
        end,
        opts.xhr
    )

    opts.xhr_enabled = vim.iter(opts.xhr):all(
        ---@param x dapjs.XHRBreakpoint
        function(x)
            return x.enabled
        end
    )

    require("dap-js.render").render_catalog(buf, opts.xhr, opts.xhr_enabled)

    require("dap-js.control").update_breakpoints(opts.xhr)

    return { opts.offset, opts.xhr, opts.xhr_enabled }
end

---@param line integer
---@param buf integer
---@param opts {offset: integer, xhr: dapjs.XHRBreakpoint[], xhr_enabled: boolean}
---@return  dapjs.XHRBreakpoint[]
M.update = function(line, buf, opts)
    if line == 1 or line > opts.offset then
        return opts.xhr
    end

    local index = line - 1
    local item = opts.xhr[index]

    vim.ui.input({ prompt = "New value: ", default = item.value }, function(input)
        if input then
            local duplicate = false
            for i, x in ipairs(opts.xhr) do
                if i ~= index and x.value == input then
                    duplicate = true
                    break
                end
            end

            if duplicate then
                vim.notify(string.format("'%s' already exists", input))
                return
            end

            opts.xhr[index].value = input
        end
    end)

    require("dap-js.render").render_catalog(buf, opts.xhr, opts.xhr_enabled)

    require("dap-js.control").update_breakpoints(opts.xhr)

    return opts.xhr
end

---@param line integer
---@param buf integer
---@param opts {offset: integer, xhr: dapjs.XHRBreakpoint[], xhr_enabled: boolean}
---@return boolean
M.toggle = function(line, buf, opts)
    if line == 1 then
        opts.xhr_enabled = not opts.xhr_enabled

        for _, x in ipairs(opts.xhr) do
            x.enabled = opts.xhr_enabled
        end
    elseif line <= opts.offset then
        opts.xhr[line - 1].enabled = not opts.xhr[line - 1].enabled

        local all_enabled = vim.iter(opts.xhr):all(
            ---@param x dapjs.XHRBreakpoint
            function(x)
                return x.enabled
            end
        )

        opts.xhr_enabled = all_enabled
    else
        local index = require("dap-js.index")[line - opts.offset]

        local catalog = require("dap-js.catalog")

        if type(index) == "number" then
            catalog[index].enabled = not catalog[index].enabled

            for _, v in ipairs(catalog[index].breakpoints) do
                v.enabled = catalog[index].enabled
            end
        else
            ---@cast index [integer,integer]

            local i, j = unpack(index)

            catalog[i].breakpoints[j].enabled = not catalog[i].breakpoints[j].enabled

            local all_enabled = vim.iter(catalog[i].breakpoints):all(
                ---@param v dapjs.CustomBreakpoint
                function(v)
                    return v.enabled
                end
            )

            catalog[i].enabled = all_enabled
        end
    end

    require("dap-js.render").render_catalog(buf, opts.xhr, opts.xhr_enabled)

    require("dap-js.control").update_breakpoints(opts.xhr)

    return opts.xhr_enabled
end

return M
