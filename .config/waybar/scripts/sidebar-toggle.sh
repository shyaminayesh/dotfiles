#!/usr/bin/env bash
# Show/hide the sidebar waybar instance (SIGUSR1 toggles visibility).
# [w] keeps the pattern from matching this script's own command line.
pkill -USR1 -f '[w]aybar -c .*sidebar\.jsonc'
