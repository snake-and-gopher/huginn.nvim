#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
root=$(mktemp -d)
unset NVIM_APPNAME
trap 'rm -rf "$root"' EXIT
export XDG_CONFIG_HOME="$root/config" XDG_STATE_HOME="$root/state" XDG_CACHE_HOME="$root/cache"
export NVIM_LOG_FILE="$root/nvim.log"
parser=${YAML_NVIM_PATH:-${XDG_DATA_HOME:-$HOME/.local/share}/nvim/lazy/yaml.nvim}
test -f "$parser/lua/yaml.lua" || { echo "Set YAML_NVIM_PATH to the yaml.nvim checkout" >&2; exit 1; }
parser=$(cd "$parser" && pwd)
failed=0
for test in tests/smoke_*.lua; do
  echo "Running $test"
  export XDG_DATA_HOME="$root/$(basename "$test")"
  mkdir -p "$XDG_DATA_HOME/nvim/lazy"
  ln -s "$parser" "$XDG_DATA_HOME/nvim/lazy/yaml.nvim"
  nvim --headless -i NONE -u NONE --cmd 'lua vim.opt.rtp:prepend(vim.fn.getcwd())' \
    -c "luafile $test" -c 'cq!' || failed=1
  echo
done
exit "$failed"
