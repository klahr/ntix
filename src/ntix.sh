#!/usr/bin/env bash

VERSION="0.1.0"
EXTENSION="md"
if [ -z "$NTIX_STORE" ]; then
	NTIX_STORE="${HOME}/.ntix"
fi

echo_err() {
	echo "error: $@" 1>&2;
}

on_edit() {
	if [ -z "$1" ]; then
		echo_err "Missing argument. Try \"ntix help\"."
		exit 1
	fi

	local NOTE_PATH="${NTIX_STORE}/$1.${EXTENSION}"

	if [ -f "$NOTE_PATH" ]; then
		"${VISUAL:-${EDITOR:-vi}}" "$NOTE_PATH"
		git_add_all
	elif [ -d "$NTIX_STORE/$1" ]; then
		"${VISUAL:-${EDITOR:-vi}}" "$NTIX_STORE/$1"
		git_add_all
	else
		echo_err "$1 does not exists."
	fi
}

on_init() {
	if [ ! -d "$NTIX_STORE" ]; then
		mkdir -p "$NTIX_STORE"
		echo "Ntix initialized."
	else
		echo_err "Ntix has already been initialized."
	fi
}

on_insert() {
	if [ -z "$1" ]; then
		echo_err "Missing argument(s). Try \"ntix help\"."
		exit 1
	fi

	local NOTE_PATH="${NTIX_STORE}/$1.${EXTENSION}"
	local PROJECT_PATH="$(dirname "$NOTE_PATH")"

	if [ ! -d "$PROJECT_PATH" ]; then
		mkdir -p "$PROJECT_PATH"
	fi

	if [ ! -f "$NOTE_PATH" ]; then
		printf "%s\n\n" "# $(basename "$1")" > "$NOTE_PATH"
		on_edit "$@"
		git_add "$NOTE_PATH"
	else
		echo_err "Note already exists. Ignoring."
	fi
}

on_ls() {
	if [ ! -d "$NTIX_STORE" ]; then
		echo Error: no projects and notes. Try \"ntix init\".
	else
		echo "Projects and Notes"
		tree --noreport -C "$NTIX_STORE" | tail -n +2 | sed 's/\..*//'
	fi
}

on_rm() {
	if [ -z "$1" ]; then
		echo_err "Missing argument. Try \"ntix help\"."
		exit 1
	fi

	absolute_path=""
	if [ -f "$NTIX_STORE/$1.$EXTENSION" ]; then
		absolute_path="$NTIX_STORE/$1.$EXTENSION"
	elif [ -d "$NTIX_STORE/$1" ]; then
		absolute_path="$NTIX_STORE/$1"
	else
		echo_err "$1 does not exists."
		exit 1
	fi

	read -p "Are you sure you want to permanently delete $1? [y/N] " yn
	case $yn in
		y|Y) git_rm "$absolute_path" ;;
		*) ;;
	esac
}

on_show() {
	if [ -z "$1" ]; then
		on_ls
		return
	fi

	local NOTE_PATH="${NTIX_STORE}/$1.${EXTENSION}"

	if [ -f "$NOTE_PATH" ]; then
		cat "$NOTE_PATH"
	else
		echo_err "$1 does not exists."
	fi
}

on_help() {
	echo "==========================="
	echo "ntix $VERSION"
	echo "author: klarre@unix-like.se"
	echo "==========================="
	echo
	echo "usage:"
	echo "  ntix init"
	echo "    Initialize the storage in ~/.ntix."
	echo "  ntix insert <project/note>"
	echo "    Add a new Project and/or Note."
	echo "  ntix rm <project|note>"
	echo "    Remove Note or Project."
	echo "  ntix show [<project/note>]"
	echo "    Display the Note in the terminal. No argument lists the notes."
	echo "  ntix edit <project|note>"
	echo "    Edit the Note with default editor."
	echo "  ntix help"
	echo "    Show this text."
	echo "  ntix version"
	echo "    Show version number."
}

on_version() {
	echo $VERSION
}

on_git() {
	git -C "$NTIX_STORE" "$@" || exit 1
	git -C "$NTIX_STORE" add -A
	git -C "$NTIX_STORE" commit -m "Added everything."
}

on_grep() {
	grep -rin --color='auto' "$1" $NTIX_STORE/*/*.$EXTENSION 2>/dev/null | sed "s|$NTIX_STORE/||g" | sed "s|.$EXTENSION:|:|g" | sed "s|:| |2"
}

git_add() {
	is_git_repo
	if [ $? = 1 ]; then
		git -C "$NTIX_STORE" add "$1"
		git -C "$NTIX_STORE" commit -m "Added $1."
	fi
}

git_add_all() {
	is_git_repo
	if [ $? = 1 ]; then
		git -C "$NTIX_STORE" commit -a -m "Added everything."
	fi
}


git_rm() {
	is_git_repo
	if [ $? = 1 ]; then
		if [ -d "$1" ]; then
			git -C "$NTIX_STORE" rm -r "$1"
		else
			git -C "$NTIX_STORE" rm "$1"
		fi
		git -C "$NTIX_STORE" commit -m "Removed $1."
	else
		if [ -d "$1" ]; then
			rm -r "$1"
		else
			rm "$1"
		fi
	fi
}

is_git_repo() {
	if git -C "$NTIX_STORE" rev-parse --git-dir > /dev/null 2>&1; then
		return 1
	fi
	return 0
}

case "$1" in
	edit) shift;	on_edit "$@" ;;
	help|--help)		on_help ;;
	init)						on_init ;;
	insert) shift;	on_insert "$@" ;;
	rm) shift;		on_rm "$@" ;;
	show) shift;	on_show "$@" ;;
	version|--version)	on_version ;;
	git) shift;		on_git "$@" ;;
	grep) shift;	on_grep "$@" ;;
	*)				on_show "$@" ;;
esac

exit 0
