# Leonida Campfire

Experimental single-player campfire mod for GTA VI (build 1.0.2.1).

**[Download v0.4.0 ZIP](https://github.com/Wolgou/Leonida-Fire-Camp/raw/refs/heads/main/Leonida_Campfire_v0.4.0.zip)**

## v0.4.0 — native ASI and sleep
- New standalone Windows x64 ASI targeting ViceHook and designed to coexist with Kerosene. No Lua runtime needed.
- Place a campfire and logs on the ground, with particle effects and flickering light.
- Sleep near an active camp: select 1, 3, 6 or 8 in-game hours, fade to black, advance game time. No character animation or automatic saving.
- F9 standalone menu; F7 create, F8 remove. All three customizable with 74 key choices. Ctrl+Shift+F9 recovery shortcut.
- Automatic owned-entity cleanup.

For Kerosene, install only native/bin/LeonidaCampfire.asi following the [ASI installation guide](native/README.md). Do not combine editions. The older VISE Luau and ViceHook Lua editions (v0.3.0) remain included without sleep. See the [French guide](README_FR.md), [test report](RAPPORT_TESTS.md) and [technical sources](SOURCES.md).

57 simulated scenarios passed (16 ASI controller + 41 legacy scripts). Windows x64 binary compiled; **not tested in GTA VI or with Kerosene**. Rendering and game integration remain experimental. Offline story mode only.

Previous archives: [v0.3.0](Leonida_Campfire_v0.3.0.zip) · [v0.2.0](Leonida_Campfire_v0.2.0.zip) · [v0.1.0](Leonida_Campfire_v0.1.0.zip).
