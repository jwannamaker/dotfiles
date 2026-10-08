#!/usr/bin/env bash
#
# Rename Sway/SwayFX workspaces after the apps running in them, using a
# self-populating lookup table:
#
#     ~/.config/sway/workspace-names.json
#
# Any app id the script has not seen before is appended to that file with a
# derived default name. Existing entries are NEVER overwritten, so edit the
# file freely -- your values always win. Set a value to "" to hide that app.
# The file is re-read on every pass, so edits take effect on the next window
# event; no restart needed.

set -uo pipefail

CONF="${WORKSPACE_NAMES_JSON:-${XDG_CONFIG_HOME:-$HOME/.config}/sway/workspace-names.json}"
SEP=" | "   # what goes between app names
DEDUPE=1    # 1 = collapse repeats of the same app, 0 = list every window

mkdir -p -- "$(dirname -- "$CONF")"
[ -e "$CONF" ] || printf '{}\n' > "$CONF"

# Every app id on screen: Wayland app_id, falling back to the XWayland class.
JQ_IDS='
def ids:
  [ .. | objects
    | (.app_id? // .window_properties?.class?)
    | select(type == "string" and . != "")
  ];
'

# Default display name for an id the table has never seen:
#   org.gnome.Nautilus -> Nautilus      foot      -> Foot
#   chromium-browser   -> Chromium      Alacritty -> Alacritty
JQ_AUTONAME='
def autoname:
  (if test("^[A-Za-z0-9_+-]+(\\.[A-Za-z0-9_+-]+)+$")
   then (split(".") | last) else . end)
  | gsub("-(browser|desktop|bin|nightly|stable)$"; "")
  | gsub("[-_]+"; " ")
  | if . == ascii_downcase
    then (split(" ") | map((.[0:1] | ascii_upcase) + .[1:]) | join(" "))
    else . end;
'

conf_ok() { jq -e 'type == "object"' -- "$CONF" >/dev/null 2>&1; }

# Add any unknown app ids to the table, keeping every existing value.
learn_new_apps() {
    local ids merged
    conf_ok || {
        printf '%s: %s is not a valid JSON object, leaving it alone\n' \
               "${0##*/}" "$CONF" >&2
        return 1
    }
    ids=$(jq -c "$JQ_IDS"'ids | unique' <<<"$1") || return 1
    merged=$(jq -S --argjson ids "$ids" "$JQ_AUTONAME"'
        ($ids | map({key: ., value: autoname}) | from_entries) as $defaults
        | $defaults * .
    ' -- "$CONF") || return 1
    # only touch the file when something actually changed
    [ "$merged" = "$(jq -S . -- "$CONF")" ] && return 0
    printf '%s\n' "$merged" > "$CONF.tmp" && mv -f -- "$CONF.tmp" "$CONF"
}

rename_workspaces() {
    local names ws apps
    names=$(conf_ok && cat -- "$CONF") || names='{}'
    jq -r --argjson names "$names" \
          --arg sep "$SEP" \
          --argjson dedupe "$DEDUPE" \
          "$JQ_IDS"'
        .. | objects | select(.type == "workspace")
        | [ .name,
            ( ids
              | map($names[.] // .)
              | map(select(. != ""))
              | if $dedupe == 1
                then reduce .[] as $a ([]; if index($a) then . else . + [$a] end)
                else . end
              | join($sep)
            )
          ] | @tsv
    ' <<<"$1" | while IFS=$'\t' read -r ws apps; do
        [ -n "$apps" ] && [ "$ws" != "$apps" ] && \
            swaymsg "rename workspace \"${ws//\"/\\\"}\" to \"${apps//\"/\\\"}\"" >/dev/null
    done
}

update_workspaces() {
    local tree
    tree=$(swaymsg -t get_tree) || return
    learn_new_apps "$tree"
    rename_workspaces "$tree"
}

update_workspaces
swaymsg -t subscribe -m '["window", "workspace"]' | \
while read -r _; do
    update_workspaces
done
