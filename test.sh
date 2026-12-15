#!/bin/sh
set -eu
plugin=$(CDPATH= cd -P -- "$(dirname "$0")" && pwd)
mise=$(command -v mise)
bin=$(dirname "$(command -v xdg-shinobi)")
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
xdg-shinobi --export-env --format mise > "$tmp/static.toml"
xdg-shinobi --export-env --format json > "$tmp/catalog.json"
home=$(cd -P "$tmp" && pwd -P)
isolated() (
    cd "$home"
    env -i HOME="$home" PATH="$bin:/usr/bin:/bin" MISE_AUTO_INSTALL=false MISE_OFFLINE=true \
        MISE_TRUSTED_CONFIG_PATHS="$home" MISE_DATA_DIR="$home/mise-data" "$@"
)
isolated "$mise" plugins link xdg "$plugin"
compare() {
    cp "$home/static.toml" "$home/mise.toml"
    isolated "$@" "$mise" env --json > "$home/expected.json"
    printf '[env]\n_.xdg = { tools = true }\n' > "$home/mise.toml"
    isolated "$@" "$mise" env --json > "$home/actual.json"

    jq -en --slurpfile catalog "$home/catalog.json" --slurpfile expected "$home/expected.json" --slurpfile actual "$home/actual.json" '
        ($catalog[0] | keys) as $keys
        | if ($keys | length) > 0 and ($keys - ($expected[0] | keys)) == [] and $actual == $expected
          then "Matched \($keys | length) XDG variables"
          else error("Environment mismatch") end'

    printf '[env]\n_.xdg = { tools = true, exclude = ["GOPATH", "CARGO_HOME"] }\n' > "$home/mise.toml"
    isolated "$@" "$mise" env --json > "$home/limited.json"

    jq -e --slurpfile expected "$home/expected.json" '. == ($expected[0] | del(.GOPATH, .CARGO_HOME))' "$home/limited.json" >/dev/null

}
compare
compare XDG_CONFIG_HOME="$home/custom config" XDG_CACHE_HOME="$home/custom cache" \
    XDG_DATA_HOME="$home/custom data" XDG_STATE_HOME="$home/custom state"

# Before bootstrap installs the tool, env evaluation must still work.
bin=/usr/bin
isolated "$mise" env --json > "$home/missing.json"
jq -e 'has("ACKRC") | not' "$home/missing.json" >/dev/null
printf '[env]\n_.xdg = { tools = true, exclude = ["bad;name"] }\n' > "$home/mise.toml"
if isolated "$mise" env --json 2>"$home/error"; then exit 1; fi
grep -q 'Invalid XDG exclusion' "$home/error"

# Missing tools are normal during bootstrap. An installed tool that fails
# must fail activation rather than silently dropping the XDG defaults.
bin="$home/bin"
mkdir "$bin"
ln -s /usr/bin/false "$bin/xdg-shinobi"
printf '[env]\n_.xdg = { tools = true }\n' > "$home/mise.toml"
if isolated "$mise" env --json >"$home/failed.json" 2>"$home/error"; then
    echo "Expected activation to fail when the exporter fails" >&2
    exit 1
fi
grep -qi 'command failed' "$home/error"
