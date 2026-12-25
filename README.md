<p align="center"><img src="docs/icon.png" width="112" alt=""></p>
<h1 align="center">Clipbar</h1>
<p align="center"><b>The last 50 things you copied. Nowhere but in memory.</b></p>

<p align="center"><img src="docs/demo.gif" width="860" alt="Animation: a shortcut opens the list of copied texts, typing finds one, a click copies it"></p>

Clipbar keeps the last 50 texts you copied. Open it, click one, and paste it as usual.

Nothing is written to disk or sent anywhere. Quit Clipbar and the list is gone.

## Install

```sh
brew tap iiy9/clipbar https://github.com/iiy9/clipbar
brew install iiy9/clipbar/clipbar
clipbar
```

The last command copies Clipbar to `/Applications` and opens it. Run it again after an update.

Homebrew builds Clipbar on your Mac, which needs Xcode or its Command Line Tools, version 27 on macOS 27. There is no ready-made download, because the app is not notarized by Apple.

To build it without Homebrew:

```sh
git clone https://github.com/iiy9/clipbar
cd clipbar
./build.sh install
```

Requires macOS 26 or later and Apple silicon. Tested on macOS 27.

## Use

- **Press ⌃⌘V** or click the icon to open the list.
- **Type** to search. Return copies the first match.
- **Click a text** to copy it, then paste with ⌘V.
- **✕** removes one text, **Clear** removes all.

## Limits

- Text only. Images and files are not kept.
- Clipbar skips anything a password manager marks as private. An app that does not mark its passwords cannot be told apart from normal text.
- macOS may ask whether Clipbar can read what you copy. Without that, the list stays empty.
- The shortcut cannot be changed yet.

## Uninstall

Turn off **Start at login**, then:

```sh
clipbar uninstall
brew uninstall clipbar
```

## Files

| File | What it does |
|---|---|
| `Sources/HotKey.swift` | The system-wide shortcut |
| `Sources/MenuApp.swift` | The menu bar icon, shared by this family |
| `Sources/Panel.swift` | The list and the panel |
| `build.sh` | Build and install |
| `Tools/demo.sh` | Redraws the animation above, from the real panel and made-up data |

## More from this family

<p align="center">
  <a href="https://github.com/iiy9/tuckbar"><img src="https://raw.githubusercontent.com/iiy9/tuckbar/main/docs/card.png" width="32%" alt="Tuckbar: hide menu bar icons, or group them behind one"></a>
  <a href="https://github.com/iiy9/portbar"><img src="https://raw.githubusercontent.com/iiy9/portbar/main/docs/card.png" width="32%" alt="Portbar: see what runs on which port, and stop it"></a>
  <a href="https://github.com/iiy9/cambar"><img src="https://raw.githubusercontent.com/iiy9/cambar/main/docs/card.png" width="32%" alt="Cambar: check yourself before the call"></a>
</p>

Too many icons now? Tuckbar puts them behind one.

## Contributing

Bug reports, ideas and pull requests are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

[MIT license](LICENSE)
