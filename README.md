# Fate.pw

**Universal Roblox Script Hub** — A sleek, modern script hub that works across any Roblox game. Toggle features with a single keybind and customize your experience with built-in themes.

![Fate.pw](assets/icons/logo.svg)

## ✨ Features

- **Universal** — Works on any Roblox game without game-specific configuration
- **8 Built-in Scripts** — Infinite Jump, Speed, ESP, Fly, Noclip, Fullbright, Anti-AFK, God Mode
- **Custom Themes** — 4 built-in color themes (Default, Midnight, Crimson, Ocean)
- **Smooth Animations** — Tweened UI with blur effects
- **Notification System** — Real-time feedback for every action
- **Search & Filter** — Instantly find scripts by name
- **Watermark** — Persistent branded overlay
- **Anti-Detection** — Auto-rebuilds GUI if removed by anti-cheat
- **Keybind Toggle** — Press `Right Ctrl` to open/close the hub

## 🎮 Supported Scripts

| Script | Category | Description |
|---|---|---|
| Infinite Jump | Movement | Jump without cooldown |
| Speed Hack | Movement | Multiply walk speed |
| ESP Highlight | Visual | See all players through walls |
| Fly | Movement | Free-flight with WASD |
| Noclip | Movement | Walk through walls |
| Fullbright | Visual | Maximum brightness |
| Anti-AFK | Utility | Prevent idle kicks |
| God Mode | Combat | Infinite health |

## 🖥️ Preview

```
┌─────────────────────────────────────┐
│  Fate.pw  [UNIVERSAL]         [✕]  │
├──────────┬──────────────────────────┤
│ Movement │  ⬆️ Infinite Jump   [ON] │
│ Visual   │  💨 Speed Hack     [OFF] │
│ Combat   │  👁️ ESP Highlight  [OFF] │
│ Utility  │  🕊️ Fly           [OFF] │
│          │  👻 Noclip         [OFF] │
│          │  ☀️ Fullbright     [OFF] │
│          │  🛡️ Anti-AFK       [ON] │
│          │  ⚡ God Mode       [OFF] │
└──────────┴──────────────────────────┘
```

## 📁 Project Structure

```
Fate.pw/
├── src/
│   ├── Client/
│   │   └── FateHub.client.lua     # Main hub loader & UI
│   ├── Server/                     # Server-side (reserved)
│   ├── Shared/
│   │   ├── Config.lua              # Hub configuration
│   │   └── Theme.lua               # Theme definitions (4 themes)
│   ├── Modules/
│   │   ├── UIHelper.lua            # Reusable UI component factory
│   │   └── Network.lua             # API client for remote scripts
│   └── UI/                         # UI component files
├── assets/
│   ├── icons/
│   │   ├── logo.svg                # Fate.pw logo (SVG)
│   │   ├── logo.png                # AI-generated logo
│   │   ├── hub.svg                 # Hub icon
│   │   ├── close.svg               # Close button
│   │   ├── settings.svg            # Settings gear
│   │   ├── scripts.svg             # Script document
│   │   ├── minimize.svg            # Minimize button
│   │   ├── search.svg              # Search magnifier
│   │   ├── refresh.svg             # Refresh arrows
│   │   ├── hub-icon.png            # AI-generated hub icon
│   │   └── close-icon.png          # AI-generated close icon
│   └── README.md
├── tests/                           # Unit tests
├── docs/                            # Documentation
├── .gitignore
├── .luaurc                          # Luau strict mode
├── default.project.json             # Rojo project file
├── LICENSE
└── README.md
```

## 🚀 Setup

### Via Rojo (Recommended)

```bash
git clone https://github.com/Sethdsai/Fate.pw.git
cd Fate.pw
rojo serve
```

Then connect in Roblox Studio via the Rojo plugin (`Ctrl+Shift+P` → "Rojo").

### Manual Import

1. Download the repo as a ZIP
2. Open Roblox Studio
3. Place `src/Shared` → `ReplicatedStorage/FateHub/Shared`
4. Place `src/Modules` → `ReplicatedStorage/FateHub/Modules`
5. Place `src/Client/FateHub.client.lua` → `StarterPlayerScripts`

## ⌨️ Controls

| Key | Action |
|---|---|
| `Right Ctrl` | Toggle hub open/close |
| `Click` | Toggle script ON/OFF |

## 🎨 Themes

| Theme | Primary Color | Vibe |
|---|---|---|
| Default | Purple/Cyan | Classic |
| Midnight | Indigo/Blue | Dark & cool |
| Crimson | Red/Orange | Bold & aggressive |
| Ocean | Cyan/Blue | Calm & clean |

## 🛠️ Built With

- **Luau** — Roblox's typed Lua dialect
- **Roblox Studio** — Game engine
- **Rojo** — Live sync tool
- **AI-Generated Icons** — Logo and UI assets

## 📄 License

MIT License — see [LICENSE](LICENSE) for details.

---

*Built by [Sethdsai](https://github.com/Sethdsai) — Fate.pw*
