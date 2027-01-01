<div align="center">

# 🦆 dockduck

**Intelligent autohide for the macOS Dock. It ducks only when a window needs the space.**

![Platform](https://img.shields.io/badge/platform-macOS-000000?logo=apple&logoColor=white)
![Swift](https://img.shields.io/badge/Swift-F05138?logo=swift&logoColor=white)
![Dependencies](https://img.shields.io/badge/dependencies-none-brightgreen)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](LICENSE)

<img src="assets/demo.svg" alt="Illustration: the Dock stays visible with a small window and hides with a big one" width="900">

</div>

## ✨ Features

- Dock stays visible while your windows are small
- Hides when a window reaches into its area, including maximised windows
- One Swift file, no third-party apps
- Starts at login
- Lightweight: a small background process that checks window positions twice a second

## 🚀 Install

Needs the Xcode Command Line Tools (`xcode-select --install`).

```sh
git clone https://github.com/aria-dev/dockduck.git
cd dockduck
./install.sh
```

To remove it, run `./uninstall.sh`.

## ⚙️ How it works

Twice a second it reads on-screen window bounds and turns the Dock's autohide setting on or off. It does not read window contents or use the network.

To see what is making the Dock hide:

```sh
~/.local/share/dockduck/dockduck --debug
```

## ⚠️ Limitations

- Uses private CoreDock functions, so a macOS update may break it. Built and run on macOS 27.3.1 only.
- Assumes the Dock is at the bottom of the screen.
- With several displays, only windows on the display where the Dock last appeared count.
- Any window wider and taller than 100 points that reaches the Dock's height hides it.

## 📄 License

[MIT](LICENSE)
