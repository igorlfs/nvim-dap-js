local M = {}

---@param config dapjs.ConfigStrict
M.validate = function(config)
    local util = require("dap-js.validate.util")

    util.validate("config", {
        icons = { config.icons, "table" },
        views = { config.views, "table" },
    }, config)

    util.validate("config.icons", {
        enabled = { config.icons.enabled, "string" },
        disabled = { config.icons.disabled, "string" },
        pending = { config.icons.pending, "string" },
        finished = { config.icons.finished, "string" },
        unknown = { config.icons.unknown, "string" },
        error = { config.icons.error, "string" },
    }, config.icons)

    util.validate("config.views", {
        instrumentation = { config.views.instrumentation, "table" },
        excluded_callers = { config.views.excluded_callers, "table" },
        network = { config.views.network, "table" },
    }, config.views)

    for view_name, view in pairs(config.views) do
        util.validate("config.views." .. view_name, {
            label = { view.label, { "string", "function" } },
            trigger = { view.trigger, "string" },
            keymaps = { view.keymaps, "table" },
        }, view)
    end

    local view_keymaps = config.views.instrumentation.keymaps
    util.validate("config.views.instrumentation.keymaps", {
        toggle = { view_keymaps.toggle, { "string", "table" } },
        insert = { view_keymaps.insert, { "string", "table" } },
        remove = { view_keymaps.remove, { "string", "table" } },
        update = { view_keymaps.update, { "string", "table" } },
    }, view_keymaps)

    view_keymaps = config.views.excluded_callers.keymaps
    util.validate("config.views.excluded_callers.keymaps", {
        clear = { view_keymaps.clear, { "string", "table" } },
        remove = { view_keymaps.remove, { "string", "table" } },
        jump_to_caller = { view_keymaps.jump_to_caller, { "string", "table" } },
        jump_to_target = { view_keymaps.jump_to_target, { "string", "table" } },
    }, view_keymaps)

    view_keymaps = config.views.network.keymaps
    util.validate("config.views.network.keymaps", {
        clear = { view_keymaps.clear, { "string", "table" } },
        copy_url = { view_keymaps.copy_url, { "string", "table" } },
        replay = { view_keymaps.replay, { "string", "table" } },
        open_response_body = { view_keymaps.open_response_body, { "string", "table" } },
        to_curl = { view_keymaps.to_curl, { "string", "table" } },
    }, view_keymaps)
end

return M
