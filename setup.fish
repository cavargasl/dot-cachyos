#!/usr/bin/env fish
# Punto de entrada para fish; la lógica vive en setup.sh (bash).
set -l dir (dirname (status -f))
exec bash "$dir/setup.sh" $argv
