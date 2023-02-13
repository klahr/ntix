#!/usr/bin/env bash

VERSION="0.1.0"
EXTENSION="md"
NOTEIX_STORE="${HOME}/.noteix"

echo_err() {
	echo "error: $@" 1>&2;
}

on_edit() {
	if [ -z "$1" ] && [ -z "$2" ] ; then
		echo_err "Missing argument(s). Try \"noteix help\"."
		exit 1
	fi

	if [ -z "$2" ] ; then
		if [ -d "$NOTEIX_STORE/$1" ] ; then
			"${VISUAL:-${EDITOR:-vi}}" "$NOTEIX_STORE/$1"
		else
			echo_err "$1 does not exists."
		fi
		return
	fi

	local NOTE_PATH="${NOTEIX_STORE}/$1/$2.${EXTENSION}"

	if [ -f "$NOTE_PATH" ] ; then
		"${VISUAL:-${EDITOR:-vi}}" "$NOTE_PATH"
	else
		echo_err "$1/$2 does not exists."
	fi
}

on_init() {
	if [ ! -d "$NOTEIX_STORE" ] ; then
		mkdir -p "$NOTEIX_STORE"
		echo "Noteix initialized."
	else
		echo_err "Noteix has already been initialized."
	fi
}

on_insert() {
	if [ -z "$1" ] | [ -z "$2" ] ; then
		echo_err "Missing argument(s). Try \"noteix help\"."
		exit 1
	fi

	local PROJECT_PATH="${NOTEIX_STORE}/$1"
	local NOTE_PATH="${NOTEIX_STORE}/$1/$2.${EXTENSION}"

	if [ ! -d "$PROJECT_PATH" ] ; then
		mkdir -p "$PROJECT_PATH"
	fi

	if [ ! -f "$NOTE_PATH" ] ; then
		printf "%s\n\n" "# $2" > "$NOTE_PATH"
		on_edit "$@"
		git_add "$NOTE_PATH"
	else
		echo_err "Note already exists. Ignoring."
	fi
}

on_ls() {
	if [ ! -d "$NOTEIX_STORE" ] ; then
		echo Error: no projects and notes. Try \"noteix init\".
	else
		echo "Projects and Notes"
		tree --noreport -C "$NOTEIX_STORE" | tail -n +2 | sed 's/\..*//'
	fi
}

on_rm() {
	if [ -z "$1" ] ; then
		echo_err "Missing argument(s). Try \"noteix help\"."
		exit 1
	fi

	if [ -z "$2" ] ; then
		if [ ! -d "${NOTEIX_STORE}/$1" ] ; then
			echo_err "$1 is not a valid project."
			exit 1
		fi
		read -p "Are you sure you want to permanently delete $1? [y/N] " yn
		case $yn in
			y|Y) rm -r "${NOTEIX_STORE}/$1" ;;
			*) ;;
		esac
		return
	fi

	local NOTE_PATH="${NOTEIX_STORE}/$1/$2.${EXTENSION}"

	if [ -f "$NOTE_PATH" ] ; then
		read -p "Are you sure you want to permanently delete $1/$2? [y/N] " yn
		case $yn in
			y|Y) git_rm "$NOTE_PATH" ;;
			*) ;;
		esac
	else
		echo_err "$1/$2 does not exists."
	fi
}

on_show() {
	if [ -z "$1" ] | [ -z "$2" ] ; then
		echo_err "Missing argument(s). Try \"noteix help\"."
		exit 1
	fi

	local NOTE_PATH="${NOTEIX_STORE}/$1/$2.${EXTENSION}"

	if [ -f "$NOTE_PATH" ] ; then
		more "$NOTE_PATH"
	else
		echo_err "$1/$2 does not exists."
	fi
}

on_help() {
	echo "==========================="
	echo "noteix $VERSION"
	echo "author: klarre@unix-like.se"
	echo "==========================="
	echo
	echo "usage:"
	echo "  noteix init"
	echo "    Initialize the storage in ~/.noteix."
	echo "  noteix insert <project> <note>"
	echo "    Add a new Project and/or Note."
	echo "  noteix rm <project> [note]"
	echo "    Remove Note or Project."
	echo "  noteix show <project> <note>"
	echo "    Display the Note in the terminal."
	echo "  noteix ls"
	echo "    List Projects and Notes."
	echo "  noteix edit <project> <note>"
	echo "    Edit the Note with default editor."
	echo "  noteix help"
	echo "    Show this text."
	echo "  noteix version"
	echo "    Show version number."
}

on_version() {
	echo $VERSION
}

on_git() {
	git -C "$NOTEIX_STORE" "$@" || exit 1
	git -C "$NOTEIX_STORE" add -A
	git -C "$NOTEIX_STORE" commit -m "Added everything."
}

git_add() {
	is_git_repo
	if [ $? = 1 ] ; then
		git -C "$NOTEIX_STORE" add "$1"
		git -C "$NOTEIX_STORE" commit -m "Added $1."
	fi
}

git_rm() {
	is_git_repo
	if [ $? = 1 ] ; then
		git -C "$NOTEIX_STORE" rm "$1"
		git -C "$NOTEIX_STORE" commit -m "Removed $1."
	else
		rm "$1"
	fi
}

is_git_repo() {
	if git -C "$NOTEIX_STORE" rev-parse --git-dir > /dev/null 2>&1; then
		return 1
	fi
	return 0
}

on_else() {
	on_ls
}

case "$1" in
	edit) shift;	on_edit "$@" ;;
	help) shift;	on_help ;;
	init) shift;	on_init ;;
	insert) shift;	on_insert "$@" ;;
	ls) shift;		on_ls ;;
	rm) shift;		on_rm "$@" ;;
	show) shift;	on_show "$@" ;;
	version) shift;	on_version ;;
	git) shift;		on_git "$@" ;;
	*)				on_else ;;
esac

exit 0
