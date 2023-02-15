% NOTEIX(1) noteix 0.1.0
% Joachim Klahr
% February 2023

# NAME
noteix - Hierarchical note-taking application with git synchronization support.

# SYNOPSIS
**noteix** [*COMMAND*] [*ARGUMENT*]

# DESCRIPTION
**noteix** My Description.

# COMMANDS
**init**
: Initializes the folder.

**insert**
: Adds a new note.

**rm**
: Removes a note.

**show**
: Print a note the screen.

**ls**
: Print all projects and notes.

**edit**
: Opens a note in your configured editor (VISUAL, EDITOR, vi).

**help**
: Show help.

**version**
: Print application version to screen.

# EXAMPLE
```
$ ntix init
$ ntix git init # Optional git support.
$ ntix insert Snippets/Golang
$ ntix ls
$ ntix edit Snippets/Golang
$ ntix git push # Optional git support.
$ ntix show Snippets/Golang
```