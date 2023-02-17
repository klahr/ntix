#!/usr/bin/env bash

shopt -s nullglob globstar

if [[ -n $WAYLAND_DISPLAY ]]; then
	dmenu=dmenu-wl
elif [[ -n $DISPLAY ]]; then
	dmenu=dmenu
else
	exit 1
fi

prefix="${HOME}/.ntix"
notes=( "$prefix"/**/*.md )
notes=( "${notes[@]#"$prefix"/}" )
notes=( "${notes[@]%.md}" )

note=$(printf '%s\n' "${notes[@]}" | "$dmenu" "$@")

[[ -n $note ]] || exit

eval "$(ntix edit "$note")" 2>/dev/null
