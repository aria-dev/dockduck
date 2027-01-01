# dockduck

Intelligent autohide for the macOS Dock. The Dock stays visible while your windows are small, and hides when one reaches into its area, including maximised windows.

## Install

Needs the Xcode Command Line Tools (`xcode-select --install`).

```sh
git clone https://github.com/aria-dev/dockduck.git
cd dockduck
./install.sh
```

It starts at login. To remove it, run `./uninstall.sh`.

## How it works

Twice a second it reads on-screen window bounds and turns the Dock's autohide setting on or off. It does not read window contents or use the network.

To see what is making the Dock hide:

```sh
~/.local/share/dockduck/dockduck --debug
```

## Limitations

- Uses private CoreDock functions, so a macOS update may break it. Built and run on macOS 27.3.1 only.
- Assumes the Dock is at the bottom of the screen.
- With several displays, only windows on the display where the Dock last appeared count.
- Any window wider and taller than 100 points that reaches the Dock's height hides it.
