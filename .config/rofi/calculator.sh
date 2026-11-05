#!/usr/bin/env bash
# Native rofi-calc shows results while typing; Enter copies the current result.
set -euo pipefail

for dependency in rofi qalc wl-copy; do
    if ! command -v "$dependency" >/dev/null 2>&1; then
        if command -v rofi >/dev/null 2>&1; then
            rofi -e "Calculator requires $dependency. Run the qalculate Ansible tag."
        else
            printf 'Calculator requires %s.\n' "$dependency" >&2
        fi
        exit 1
    fi
done

# Fedora/Debian builds are user-local; Arch supplies the plugin system-wide.
plugin_args=()
if [[ -f "$HOME/.local/lib/rofi/libcalc.so" ]]; then
    plugin_args=(-plugin-path "$HOME/.local/lib/rofi")
fi

# Capture stdout rather than interpolating calculator input into a shell command.
if result=$(rofi "${plugin_args[@]}" -show calc -modi calc \
    -no-show-match -no-sort -no-history -terse -lines 0 \
    -hint-welcome 'Type a calculation; Enter copies the result' \
    -theme-str 'mainbox { children: [inputbar, message]; } entry { placeholder: "Enter a calculation"; }'); then
    if [[ -n "$result" ]]; then
        printf '%s' "$result" | wl-copy
    fi
fi
