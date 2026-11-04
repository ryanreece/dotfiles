#!/usr/bin/env bash
# Qalculate-backed Rofi dialog for Wayland. No input is evaluated by the shell.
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

expression=''
while true; do
    if ! expression=$(rofi -dmenu -p 'Calculate' -filter "$expression" \
        -mesg 'Enter an expression, e.g. (25 * 4) / 3 or 10 inches to cm' \
        -theme-str 'entry { placeholder: "Enter a calculation"; }' </dev/null); then
        exit 0
    fi
    [[ -n "${expression//[[:space:]]/}" ]] || exit 0

    # Leading whitespace prevents expressions from being parsed as CLI options.
    # Limit calculation time and close stdin so qalc cannot prompt interactively.
    if ! result=$(qalc --terse --time 2000 " $expression" </dev/null 2>&1) || [[ -z "$result" ]]; then
        rofi -e "Could not calculate: $expression" || true
        continue
    fi

    # Result output is a single selectable row, even when qalc returns newlines.
    result=${result//$'\n'/ }
    if printf '%s\n' "$result" | rofi -dmenu -only-match -p 'Result' \
        -mesg 'Enter to copy; Escape to cancel' >/dev/null; then
        printf '%s' "$result" | wl-copy
    fi
    exit 0
done
