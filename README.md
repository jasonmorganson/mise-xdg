# mise-xdg

A [Mise environment plugin](https://mise.jdx.dev/env-plugin-development.html) for macOS and Linux. It sets 161 application paths using the [xdg-shinobi v0.4.0](https://github.com/jasonmorganson/xdg-shinobi/tree/v0.4.0) catalog. The Lua hook runs locally without invoking the exporter.

## Install

Add these sections to your mise.toml and run `mise env`. Review the plugin before accepting the install prompt. Tested with Mise 2026.12.7.

```toml
[plugins]
xdg = "https://github.com/jasonmorganson/mise-xdg#v0.1.0"

[env]
_.xdg = {}
```

Review [the mappings](hooks/mise_env.lua) first. Included settings override inherited values and can change where applications look for configuration and credentials. Existing files stay in place. To keep specific variables unchanged, replace the directive with `_.xdg = { exclude = ["GOPATH", "CARGO_HOME"] }`. Names are case-sensitive.

The hook uses your XDG config, data, cache and state roots. The default cache is ~/Library/Caches on macOS and ~/.cache on Linux. Manage PATH and the roots themselves separately.

## Maintenance

With Mise, jq and xdg-shinobi 0.4.0 on PATH, run these commands from the plugin directory.

```sh
sh generate.sh --check
sh test.sh
```

The tests compare default and custom roots with the native Mise export and verify exclusions. Edit hook.lua.in for runtime changes, then run `sh generate.sh` to rebuild hooks/mise_env.lua.

Distributed under GPL-3.0. See [LICENSE](LICENSE).
