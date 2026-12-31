local M = {}

local json = vim.json

---@param req dapjs.Request
local to_curl_command = function(req)
    local args = { "curl", "-v" }
    if req.request.method ~= "GET" then
        args[#args + 1] = string.format("-X %s", req.request.method)
    end

    for k, v in pairs(req.request.headers) do
        args[#args + 1] = string.format("-H '%s: %s'", k, v)
    end

    if not vim.tbl_isempty(req.request.post_data_entries or {}) then
        local util = require("dap-js.network.util")

        local mapped = vim.tbl_map(
            ---@param value dapjs.PostDataEntry
            function(value)
                return value.bytes or ""
            end,
            req.request.post_data_entries
        )
        local parts = table.concat(mapped, "")
        local bytes = vim.base64.decode(parts)

        local binary = not util.is_utf8(bytes)

        local data = binary and "--data-binary '<data>'" or string.format("-d '%s'", bytes)
        args[#args + 1] = data
    end

    args[#args + 1] = string.format("'%s'", req.request.url)

    return table.concat(args, " ")
end

---Must be called from a coroutine
---@param req dapjs.Request
---@param session? dap.Session
M.to_curl = function(req, session)
    local command = to_curl_command(req)

    local response = req.response
    if response == nil then
        return command
    end

    local parts = { command }

    parts[#parts + 1] = string.format("< HTTP %s", response.status)

    for k, v in pairs(response.headers) do
        parts[#parts + 1] = string.format("< %s: %s", k, v)
    end

    parts[#parts + 1] = "<"

    local failure = req.failure

    if failure then
        parts[#parts + 1] = ""
        parts[#parts + 1] = failure.error_text
        if failure.blocked_reason then
            parts[#parts + 1] = failure.blocked_reason
        elseif failure.cors_error_status then
            parts[#parts + 1] = failure.cors_error_status.cors_error
        end
    end

    if not vim.tbl_contains({ "finished", "failed" }, req.state.status) or session == nil then
        return table.concat(parts, "\n")
    end

    local util = require("dap-js.network.util")

    local _, result = session:request("networkCall", {
        method = "getResponseBody",
        params = { requestId = req.id },
    })

    if result then
        ---@cast result {body: string; base64Encoded: boolean}

        local body = result.body

        if result.base64Encoded then
            body = vim.base64.decode(body)
        end

        local binary = not util.is_utf8(body)

        if binary then
            parts[#parts + 1] = string.format("[binary data as base64]: %s", vim.base64.encode(body))
        else
            local ok, decoded = pcall(json.decode, body)
            if ok then
                local encoded = json.encode(decoded, { indent = "  ", sort_keys = true })
                parts[#parts + 1] = encoded
            else
                parts[#parts + 1] = body
            end
        end

        return table.concat(parts, "\n")
    else
        return table.concat(parts, "\n")
    end
end

return M
