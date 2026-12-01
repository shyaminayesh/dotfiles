#!/usr/bin/env bash
# Feeds the waybar sidebar from mako's notification history.
# Usage: notifications.sh header|list

history=$(makoctl history -j 2>/dev/null || echo '[]')
count=$(jq 'length' <<<"$history")

case "$1" in
bell)
    if [ "$count" -eq 0 ]; then
        jq -cn '{text: "󰂚", class: "empty"}'
    else
        jq -cn --arg c "$count" '{text: ("󰂞 " + $c), class: "has"}'
    fi
    ;;
header)
    jq -cn --arg c "$count" '{text: ("󰂚  Notifications" + (if $c == "0" then "" else "  (" + $c + ")" end) + "\n<span size=\"small\" color=\"#6e7681\">click to close</span>")}'
    ;;
list)
    if [ "$count" -eq 0 ]; then
        jq -cn '{text: "No notifications", class: "empty"}'
        exit 0
    fi
    jq -c '
        def esc: gsub("&"; "&amp;") | gsub("<"; "&lt;") | gsub(">"; "&gt;");
        def cut($n): if length > $n then .[0:$n - 1] + "…" else . end;
        {
            text: (map(
                "<span color=\"#5C8374\" size=\"small\">" + ((.app_name // "") | cut(36) | esc) + "</span>\n"
                + "<b>" + ((.summary // "") | cut(36) | esc) + "</b>"
                + (if (.body // "") != "" then "\n<span color=\"#8b949e\">" + (.body | gsub("\n"; " ") | cut(36) | esc) + "</span>" else "" end)
            ) | join("\n\n")),
            class: "has"
        }' <<<"$history"
    ;;
esac
