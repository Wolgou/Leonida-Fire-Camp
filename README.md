# Leonida-Fire-Camp
An immersive campfire mod for GTA VI single-player, featuring campfire placement, firewood props, particle effects, dynamic lighting, and automatic cleanup. Built for VISE and ViceHook using Lua and Luau. Experimental WIP.

**[Download v0.1.0 ZIP](https://github.com/Wolgou/Leonida-Fire-Camp/raw/refs/heads/main/Leonida_Campfire_v0.1.0.zip)** · [Installation en français](README_FR.md) · [Test report](RAPPORT_TESTS.md) · [Sources](SOURCES.md)

## Quick start

Choose one edition for offline story mode on build 1.0.2.1.

- **ViceHook 0.31.0+** — Copy the entire `vicehook/scripts/leonida_campfire` folder into your ViceHook mods folder under `scripts/`. This edition uses native Lua.
- **VISE** — Copy `scripts/leonida_campfire.luau` to your configured scripts directory. Requires tracked object creation extensions. VISE 0.9.1 and ViceLuau alone may lack them.

Press **F7** on level ground to set up camp. Press **F8** to remove it before reloading. The camp also clears beyond 70 metres.

**Untested in GTA VI.** All 23 simulated tests passed. Flame rendering, placement and loader compatibility still need in-game verification.
