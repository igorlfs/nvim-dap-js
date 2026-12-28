local M = {}

M.render = function()
    local fn = vim.fn
    local state = require("dap-js.excluded-callers.state")
    local ns = require("dap-js.globals").NAMESPACE

    local excluded_callers = require("dap-view.state").excluded_callers

    ---@type string[]
    local content = {}

    ---@type [integer[],integer[]][]
    local highlights = {}

    for _, excluded_caller in ipairs(excluded_callers) do
        local caller = excluded_caller.caller
        local target = excluded_caller.target

        local caller_src = fn.fnamemodify(caller.source.name, ":.") or ""
        local target_src = fn.fnamemodify(target.source.name, ":.") or ""

        local caller_str = string.format("%s (%s:%s:%s)", caller.name, caller_src, caller.line, caller.column)
        local target_str = string.format("%s (%s:%s:%s)", target.name, target_src, target.line, target.column)

        local filename_caller_start = #caller.name + 2
        local filename_caller_end = filename_caller_start + #caller_src
        local line_caller_end = filename_caller_end + 1 + #tostring(caller.line)

        local value = string.format("%s %s %s", caller_str, " ", target_str)

        local filename_target_start = #caller_str + 6 + #target.name + 2
        local filename_target_end = filename_target_start + #target_src
        local line_target_end = filename_target_end + 1 + #tostring(target.line)

        highlights[#highlights + 1] = {
            {
                filename_caller_start,
                filename_caller_end,
                line_caller_end,
            },
            {
                filename_target_start,
                filename_target_end,
                line_target_end,
            },
        }

        content[#content + 1] = value
    end

    local buf = assert(state.buf)

    require("dap-js.util").set_lines(buf, 0, -1, false, content)

    local hl = vim.hl

    for i, highlight in ipairs(highlights) do
        local caller_hl, target_hl = unpack(highlight)

        hl.range(buf, ns, "NvimDapViewFileName", { i - 1, caller_hl[1] }, { i - 1, caller_hl[2] })
        hl.range(buf, ns, "NvimDapViewLineNumber", { i - 1, caller_hl[2] + 1 }, { i - 1, caller_hl[3] })

        hl.range(buf, ns, "NvimDapViewFileName", { i - 1, target_hl[1] }, { i - 1, target_hl[2] })
        hl.range(buf, ns, "NvimDapViewLineNumber", { i - 1, target_hl[2] + 1 }, { i - 1, target_hl[3] })
    end
end

return M
