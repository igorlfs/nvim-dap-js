local M = {}

---@param req dapjs.Request
local to_curl_command = function(req)
    local args = { "curl", "-v" }
    if req.request.method ~= "GET" then
        args[#args + 1] = string.format("-X %s", req.request.method)
    end

    for k, v in pairs(req.request.headers) do
        args[#args + 1] = string.format("-H '%s: %s'", k, v)
    end

    -- TODO postDataEntries part

    args[#args + 1] = req.request.url

    return table.concat(args, " ")
end

---@param req dapjs.Request
M.to_curl = function(req)
    local command = to_curl_command(req)

    return command
end

return M
