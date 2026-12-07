# WallQuotes

An interactive wallpaper quote overlay plugin for **Omarchy 4.5+ (Quattro)** built with Quickshell.

![WallQuotes Preview](preview.png)

## Features
- Renders directly on the wallpaper layer (`WlrLayer.Bottom`) with full click-through outside the quote area
- **Four Container Styles**: pure borderless floating text (`None`), translucent `Glass` card (with independent border toggle, opacity, and corner radius), vertical `Accent Bar` (left or right), or outline `Frame`
- **Theme Presets + Live Omarchy Quattro Sync**: one-click **Omarchy**, **Classic Cinema** (vintage yellow movie subtitles), **Star Wars** (bold uppercase crawl), and **Minimal** presets, plus a **Follow Omarchy Theme** live toggle synced to `Commons.Color`
- **Legibility & Typography Controls**: `Soft Shadow` and `Cinema Outline` hardware text effects, font weight (`Light` / `Normal` / `Medium` / `Bold`), uppercase, italic, letter spacing, font family/size, alignment, and max width
- **Five Animations**: **Typewriter**, **Fade**, **Cinema Fade** (slow theatrical dissolve), **Star Wars Crawl** (3D perspective tilt + upward crawl-in), and **Instant**
- **Left-click** the quote to cycle to the next entry; **Drag** anywhere on the wallpaper to reposition; **Right-click** (or click the hover `⚙` icon) to open the live editor (with in-place quote editing)
- IPC support for optional Hyprland keybinds

## Installation

```bash
omarchy plugin add https://github.com/eriondi/omarchy-wallquotes.git --enable
```

Or open **Setup → Plugins → Add Plugin** (`Super + Space`) and paste the repository URL.

## Dependencies

None beyond the stock Omarchy 4.5+ / Quickshell runtime.

## Optional Keybinds

WallQuotes does not modify your Hyprland configuration automatically. If you want keyboard shortcuts on Omarchy 4.5+, add these to `~/.config/hypr/bindings.lua`:

```lua
o.bind("SUPER + ALT + Q", "WallQuotes Editor", "omarchy-shell wallquotes editor")
o.bind("SUPER + ALT + N", "Next Quote", "omarchy-shell wallquotes next")
o.bind("SUPER + ALT + P", "Previous Quote", "omarchy-shell wallquotes prev")
-- Optional preset switchers: omarchy | cinema | star-wars | minimal
o.bind("SUPER + ALT + C", "WallQuotes Cinema Preset", "omarchy-shell wallquotes preset cinema")
```

## Storage

Quotes and style preferences are stored locally in:
`~/.config/omarchy/wallquotes.json`

## Update & Removal

```bash
# Update
omarchy plugin update io.github.eriondi.wallquotes

# Remove
omarchy plugin remove io.github.eriondi.wallquotes
```

To delete saved quotes after removal:
```bash
rm -f ~/.config/omarchy/wallquotes.json
```

## License

MIT — see [LICENSE](LICENSE).
