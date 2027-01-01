#!/bin/sh
# Build dockduck and start it at login.
set -eu
cd "$(dirname "$0")"
command -v swiftc >/dev/null || { echo "swiftc not found. Run: xcode-select --install" >&2; exit 1; }

dir="$HOME/.local/share/dockduck"
plist="$HOME/Library/LaunchAgents/local.dockduck.plist"
mkdir -p "$dir" "$HOME/Library/LaunchAgents"

# Stop any running copy before replacing the binary.
launchctl bootout "gui/$(id -u)/local.dockduck" 2>/dev/null || true
swiftc -O dockduck.swift -o "$dir/dockduck"

cat > "$plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>local.dockduck</string>
  <key>ProgramArguments</key><array><string>$dir/dockduck</string></array>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
  <key>ProcessType</key><string>Interactive</string>
</dict></plist>
PLIST

sleep 1
launchctl bootstrap "gui/$(id -u)" "$plist"
echo "dockduck is running."
