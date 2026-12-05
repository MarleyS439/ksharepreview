<div align="center">
  <img src="data/ksharepreview.svg" width="96" height="96" alt="KSharePreview icon" />
  <h1>KSharePreview</h1>
  <p><strong>See how any link will look when shared, right from KDE Plasma</strong></p>
  <p>
    <a href="https://github.com/MarleyS439/ksharepreview/releases/latest"><img src="https://img.shields.io/github/v/release/MarleyS439/ksharepreview" alt="Latest release" /></a>
    <img src="https://img.shields.io/badge/Desktop-KDE%20Plasma%206-1D99F3.svg" alt="KDE Plasma 6" />
    <img src="https://img.shields.io/badge/Python-3.11%2B-3776AB.svg" alt="Python 3.11+" />
    <img src="https://img.shields.io/badge/Qt-6.6%2B%20%2F%20Kirigami-41CD52.svg" alt="Qt 6.6+ / Kirigami" />
    <a href="LICENSE"><img src="https://img.shields.io/badge/License-Proprietary%2C%20free%20to%20use-lightgrey.svg" alt="License: proprietary, free to use" /></a>
  </p>
  <p>
    <a href="https://marleys439.github.io/ksharepreview/"><strong>Website</strong></a> ·
    <a href="#install"><strong>Install</strong></a> ·
    <a href="https://github.com/MarleyS439/ksharepreview/releases/latest"><strong>Download</strong></a> ·
    <a href="https://marleys439.github.io/">More apps</a> ·
    <a href="README.pt-BR.md">Português (Brasil)</a>
  </p>
</div>

---

**KSharePreview** is a lightweight, native app for **KDE Plasma 6** (**Python / PySide6 / Kirigami / Breeze**) that shows how a link will look when it is shared on social networks and chat apps. Paste a URL and it reads the page's OpenGraph, Twitter/X Card and HTML metadata, previews the share cards, lists every banner and icon, and lets you copy or save what it found.

The interface is available in **English** and **Brazilian Portuguese**, chosen automatically from the system language.

## Screenshots

<p align="center">
  <img src="docs/screenshots/preview.png" width="49%" alt="Large and compact share card previews" />
  <img src="docs/screenshots/images.png" width="49%" alt="Banners and icons found on the page, with their sizes" />
  <img src="docs/screenshots/metadata-dark.png" width="49%" alt="All metadata tags in Breeze Dark" />
  <img src="docs/screenshots/preview-dark.png" width="49%" alt="Share card previews in Breeze Dark" />
</p>

## Features

1. **Preview:** the link as a **large card** (as on X, Discord and Telegram) and as a **compact card** (as on WhatsApp, Slack and LinkedIn), with banner, site name, title, description, card type, address and the page's theme color. On wide windows the two cards are shown side by side.
2. **Banners & Images:** every image the page declares (`og:image`, `og:image:secure_url`, `twitter:image`, `apple-touch-icon` and the favicon), with its real size in pixels and its address. Each one can be copied, saved to a file or opened in the browser.
3. **Metadata:** every `og:*`, `twitter:*` and `<meta>` tag, plus `<title>`, `rel=canonical` and `rel=icon`, grouped by kind. A filter narrows the list as you type and each value has a copy button. **Copy JSON** copies everything that was found.
4. **Made for sites that block bots:** when a site answers 400, 403, 406 or 429, the request is retried with other common user agents, and pages that answer with an error but still include OpenGraph tags are read anyway. Redirects are followed and the final address is shown.
5. **Quick to use:** paste with one click, press Enter to analyze, pick one of the recent links, or pass a URL on the command line.

## Install

Run this in a terminal:

```bash
curl -fsSL https://raw.githubusercontent.com/MarleyS439/ksharepreview/main/install.sh | bash
```

The installer shows what it will do and asks before changing anything. It installs for your user only, under `~/.local` (program, translations, launcher, menu entry, icon and AppStream metadata), never uses `sudo` and can be run again to update. If a dependency is missing, it stops and prints the exact command for your distribution (Arch, Debian/Ubuntu, Fedora or openSUSE) for you to run yourself.

Options go after `bash -s --`:

```bash
# See what would be done, without changing anything
curl -fsSL https://raw.githubusercontent.com/MarleyS439/ksharepreview/main/install.sh | bash -s -- --dry-run
# Uninstall
curl -fsSL https://raw.githubusercontent.com/MarleyS439/ksharepreview/main/install.sh | bash -s -- --uninstall
```

`--yes` skips the confirmation, `--prefix DIR` installs somewhere other than `~/.local` and `--ref vX.Y.Z` installs a specific release. From a clone of this repository, run `./install.sh` (same options) and `./uninstall.sh`. An install of version 0.1.0 made with pip or pipx is detected and replaced.

### Dependencies

Python 3.11+, PySide6 6.6+ (from your distribution, not from pip, so it can load the system's Kirigami), `requests`, Kirigami (KDE Frameworks 6), QtQuick.Dialogs and, for the native Breeze look, the KDE desktop style for Qt Quick. On KDE Plasma 6 most of these are already installed.

| Distribution | Command |
| --- | --- |
| Arch, CachyOS, EndeavourOS, Manjaro | `sudo pacman -S --needed python pyside6 python-requests kirigami qt6-declarative qqc2-desktop-style` |
| Debian, Ubuntu, KDE neon | `sudo apt install python3 python3-pyside6.qtcore python3-pyside6.qtgui python3-pyside6.qtwidgets python3-pyside6.qtnetwork python3-pyside6.qtqml python3-pyside6.qtquick python3-pyside6.qtquickcontrols2 python3-requests qml6-module-org-kde-kirigami qml6-module-qtquick-dialogs qml6-module-org-kde-desktop` |
| Fedora | `sudo dnf install python3 python3-pyside6 python3-requests kf6-kirigami qt6-qtdeclarative kf6-qqc2-desktop-style` |
| openSUSE | `sudo zypper install python3 python3-pyside6 python3-requests kf6-kirigami-imports qt6-declarative-imports kf6-qqc2-desktop-style` |

## Usage

Open **KSharePreview** from the application menu, paste or type an address (`example.com` is enough; `https://` is added for you) and press **Enter** or **Analyze**. You can also start it with a link:

```bash
ksharepreview https://example.com
```

`ksharepreview --version` prints the version.

## Privacy

KSharePreview has no account, no telemetry and no update check. It only connects to the addresses you ask it to analyze:

* **Analyze** downloads the page at the address you entered (following redirects). The first request uses a desktop browser user agent and asks for the page in the interface language; if the site refuses it, up to three more requests are made with other common user agents (WhatsApp, Facebook's link preview crawler and a generic one).
* After a page is read, the images it declares (banners, apple-touch-icon and favicon; if the page declares no icon, `/favicon.ico` on the same site) are downloaded to show them and measure their size.
* **Save Image…** downloads that image again and writes it to the file you chose. **Open** and **Open Link** hand the address to your web browser. **Paste** reads the clipboard only when you click it.
* The list of recent links is kept in memory only and is gone when you close the app. KSharePreview saves no settings or history; the only files it writes are the images you choose to save.

The installer downloads this repository from GitHub when it is not run from a clone.

## Development

```bash
git clone https://github.com/MarleyS439/ksharepreview.git
cd ksharepreview
python3 -m ksharepreview.main https://example.com   # run from the source tree
python3 -m unittest discover -s tests -v            # run the tests
```

* **Translations:** English is the source language. Python code marks strings with `_("…")` (from `ksharepreview/i18n.py`) and QML with `l10n.tr("…")`. The Brazilian Portuguese catalog is `ksharepreview/locale/pt_BR.po`; it is read directly at start-up, so there is nothing to compile. The language follows `LANGUAGE`, `LC_ALL`, `LC_MESSAGES` and `LANG`, like any gettext program; try `LANG=pt_BR.UTF-8 python3 -m ksharepreview.main`. The tests fail if a string is missing from the catalog or the catalog has unused entries.
* **Screenshots:** `tools/screenshots.sh` regenerates `docs/screenshots/` (1152×720, Breeze Light and Breeze Dark, English) with the real app window, offscreen and with a throwaway home folder. The page it previews is a sample served from `127.0.0.1`, so nothing is fetched from the Internet.

The license allows running the official, unmodified source code for your own use. See [CONTRIBUTING.md](CONTRIBUTING.md) to report bugs or send changes.

## License

Copyright © 2026 MarleyS439. All rights reserved.

From version 0.2.0 on, KSharePreview is **proprietary software**. Anyone, including companies, may download it and install and use it for free, on any number of computers. Redistributing it (including on the AUR, Flathub, PyPI or app stores), selling it, modifying it, creating derivative versions or reusing the code in other projects is **not** allowed without written permission. The source code is public for reference and security review only. See [LICENSE](LICENSE) for the full terms; to ask for other permissions, open an issue.

Version 0.1.0 was released under the MIT license, and copies of that version obtained under it remain under the MIT license.

Third-party libraries used by KSharePreview (Python, Qt, PySide6, KDE Frameworks, requests) remain under their own licenses. See [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md).
