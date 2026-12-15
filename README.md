# mise-xdg

A [Mise environment plugin](https://mise.jdx.dev/env-plugin-development.html) for macOS and Linux. It runs [xdg-shinobi](https://github.com/jasonmorganson/xdg-shinobi) with `--export-env --format json --resolve` and returns its results to Mise. The Rust tool owns the catalog, exclusions, validation and path resolution.

## Install

Add these entries to your mise.toml. Install the tool with `mise install` before running `mise env`. Review the plugin before accepting the install prompt.

```toml
[tools]
"github:jasonmorganson/xdg-shinobi" = "0.5.0"

[plugins]
xdg = "https://github.com/jasonmorganson/mise-xdg.git#v0.2.0"

[env]
_.xdg = { tools = true }
```

Review the export first. Included variables override inherited values and can change where applications look for configuration and credentials. Existing files stay in place. To leave specific names untouched, use `_.xdg = { tools = true, exclude = ["GOPATH", "CARGO_HOME"] }`.

The hook runs the exporter whenever Mise evaluates the directive. Before the binary is installed the hook returns no variables so bootstrap can proceed. An installed exporter that fails causes an error. The first installation needs network access. Once installed, export works offline.

## Test

With Mise, jq and xdg-shinobi 0.5.0 on PATH, run `sh test.sh`. It compares the plugin to the native Mise export in disposable homes with default and custom roots, and checks exclusions. jq is only needed for tests.

Distributed under GPL-3.0. See [LICENSE](LICENSE).
