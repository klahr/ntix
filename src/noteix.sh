#!/usr/bin/env bash

VERSION="0.1.0"
EXTENSION="md"
NOTIX_STORE="${HOME}/.notix"

echo_err() {
	echo "error: $@" 1>&2;
}

on_edit() {
	if [ -z "$1" ] && [ -z "$2" ] ; then
		echo_err "Missing argument(s). Try \"notix help\"."
		exit 1
	fi

	if [ -z "$2" ] ; then
		if [ -d "$NOTIX_STORE/$1" ] ; then
			"${VISUAL:-${EDITOR:-vi}}" "$NOTIX_STORE/$1"
		else
			echo_err "$1 does not exists."
		fi
		return
	fi

	local NOTE_PATH="${NOTIX_STORE}/$1/$2.${EXTENSION}"

	if [ -f "$NOTE_PATH" ] ; then
		"${VISUAL:-${EDITOR:-vi}}" "$NOTE_PATH"
	else
		echo_err "$1/$2 does not exists."
	fi
}

on_init() {
	if [ ! -d "$NOTIX_STORE" ] ; then
		mkdir -p "$NOTIX_STORE"
		echo "Notix initialized."
	else
		echo_err "Notix has already been initialized."
	fi
}

on_insert() {
	if [ -z "$1" ] | [ -z "$2" ] ; then
		echo_err "Missing argument(s). Try \"notix help\"."
		exit 1
	fi

	local PROJECT_PATH="${NOTIX_STORE}/$1"
	local NOTE_PATH="${NOTIX_STORE}/$1/$2.${EXTENSION}"

	if [ ! -d "$PROJECT_PATH" ] ; then
		mkdir -p "$PROJECT_PATH"
	fi

	if [ ! -f "$NOTE_PATH" ] ; then
		printf "%s\n\n" "# $2" > "$NOTE_PATH"
		on_edit "$@"
	else
		echo_err "Note already exists. Ignoring."
	fi
}

on_ls() {
	if [ ! -d "$NOTIX_STORE" ] ; then
		echo Error: no projects and notes. Try \"notix init\".
	else
		echo "Projects and Notes"
		tree --noreport -C "$NOTIX_STORE" | tail -n +2 | sed 's/\..*//'
	fi
}

on_rm() {
	if [ -z "$1" ] ; then
		echo_err "Missing argument(s). Try \"notix help\"."
		exit 1
	fi

	if [ -z "$2" ] ; then
		if [ ! -d "${NOTIX_STORE}/$1" ] ; then
			echo_err "$1 is not a valid project."
			exit 1
		fi
		read -p "Are you sure you want to permanently delete $1? [y/N]" yn
		case $yn in
			y|Y) rm -r "${NOTIX_STORE}/$1" ;;
			*) ;;
		esac
		return
	fi

	local NOTE_PATH="${NOTIX_STORE}/$1/$2.${EXTENSION}"

	if [ -f "$NOTE_PATH" ] ; then
		read -p "Are you sure you want to permanently delete $1/$2? [y/N]" yn
		case $yn in
			y|Y) rm "$NOTE_PATH" ;;
			*) ;;
		esac
	else
		echo_err "$1/$2 does not exists."
	fi
}

on_show() {
	if [ -z "$1" ] | [ -z "$2" ] ; then
		echo_err "Missing argument(s). Try \"notix help\"."
		exit 1
	fi

	local NOTE_PATH="${NOTIX_STORE}/$1/$2.${EXTENSION}"

	if [ -f "$NOTE_PATH" ] ; then
		more "$NOTE_PATH"
	else
		echo_err "$1/$2 does not exists."
	fi
}

on_help() {
	echo "==========================="
	echo "notix $VERSION"
	echo "author: klarre@unix-like.se"
	echo "==========================="
	echo
	echo "usage:"
	echo "  notix init"
	echo "    Initialize the storage in ~/.notix."
	echo "  notix insert <project> <note>"
	echo "    Add a new Project and/or Note."
	echo "  notix rm <project> [note]"
	echo "    Remove Note or Project."
	echo "  notix show <project> <note>"
	echo "    Display the Note in the terminal."
	echo "  notix ls"
	echo "    List Projects and Notes."
	echo "  notix edit <project> <note>"
	echo "    Edit the Note with default editor."
	echo "  notix help"
	echo "    Show this text."
	echo "  notix version"
	echo "    Show version number."
}

on_version() {
	echo $VERSION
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
	*)				on_else ;;
esac

exit 0
