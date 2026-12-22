#!/bin/sh

set -eu

name=$1
dir="${MISE_FISH_COMPLETIONS_DIR:-$HOME/.local/share/plugin/mise/completions}"
mkdir --parents -- "$dir"
"$@" >"$dir/$name.fish"
