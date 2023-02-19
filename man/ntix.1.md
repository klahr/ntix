% NTIX(1) ntix 0.1.0
% Joachim Klahr
% February 2023

# NAME
ntix

# SYNOPSIS
**ntix** [*COMMAND*] [*ARGUMENT*]

# DESCRIPTION
**ntix** This hierarchical note-talking application syncs with Git for version control. The user-friendly command-line interface makes organizing notes easy.

# COMMANDS
**init**
: Initializes the note storage (~/.ntix).

**insert**
: Adds a new note. Separate project and note by a slash.

**rm**
: Removes a note.

**show**
: Prints a note to the screen. If no argument is provided all notes are listed.

**edit**
: Opens a note in your configured editor (VISUAL, EDITOR, vi).

**help**
: Show help.

**version**
: Prints the application version to the screen.

# EXAMPLE
```
$ ntix init
$ ntix git init # Optional git support.
$ ntix insert Snippets/Golang
$ ntix show
$ ntix edit Snippets/Golang
$ ntix git push # Optional git support.
$ ntix show Snippets/Golang
```
