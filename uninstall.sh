#!/bin/sh
# Stop and remove dockduck. The Dock's autohide setting is left as it is (toggle: Option+Cmd+D).
set -u
launchctl bootout "gui/$(id -u)/local.dockduck" 2>/dev/null
rm -f "$HOME/Library/LaunchAgents/local.dockduck.plist" "$HOME/.local/share/dockduck/dockduck"
echo "dockduck removed."
