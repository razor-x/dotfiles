#!/bin/sh

set -eu

plugin="${MISE_FISH_PLUGIN_DIR:-$HOME/.local/share/plugin/mise}"
section=$1
shift
mkdir --parents -- "$plugin/$section"
{
  if [ "$section" = conf.d ]; then
    printf 'if status is-interactive\n'
    "$@"
    printf '\nend\n'
  else
    "$@"
  fi
} >"$plugin/$section/$1.fish"
