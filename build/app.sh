#!/bin/sh
printf '\033c\033]0;%s\a' Trabalho 3
base_path="$(dirname "$(realpath "$0")")"
"$base_path/app.x86_64" "$@"
