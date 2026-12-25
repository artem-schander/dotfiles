#!/usr/bin/env bash
# Turn on natural scrolling for the input devices whose xinput name matches a pattern.
# Usage: inverse-scroll.sh mouse|touchpad|trackpoint

pattern=${1:?usage: inverse-scroll.sh mouse|touchpad|trackpoint}

command -v xinput >/dev/null || exit 0

ids=$(xinput list | grep -i "$pattern" | grep -o 'id=[0-9]*' | cut -d= -f2)
[ -n "$ids" ] || { echo "No $pattern found"; exit 0; }

for id in $ids; do
    property=$(xinput list-props "$id" | grep "Natural Scrolling Enabled (" | cut -d'(' -f2 | cut -d')' -f1)
    [ -n "$property" ] && xinput --set-prop "$id" "$property" 1
done
exit 0
