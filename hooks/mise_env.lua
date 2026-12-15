local cmd = require("cmd")
local json = require("json")

function PLUGIN:MiseEnv(ctx)
    local command = "command -v xdg-shinobi >/dev/null || { echo '{}'; exit 0; }; xdg-shinobi --export-env --format json --resolve"
    for _, name in ipairs(ctx.options.exclude or {}) do
        assert(type(name) == "string" and name:match("^[A-Za-z_][A-Za-z0-9_]*$"), "Invalid XDG exclusion")
        command = command .. " --exclude " .. name
    end
    local output, err = cmd.exec(command)
    if err then error("xdg-shinobi export failed: " .. tostring(err)) end
    local env = {}
    for name, value in pairs(json.decode(output)) do
        table.insert(env, { key = name, value = value })
    end
    return { env = env, cacheable = false }
end
