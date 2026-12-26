# Leonida Campfire

Experimental GTA VI single-player campfire mod for ViceHook and VISE (build 1.0.2.1).

**[Download v0.3.0 ZIP](https://github.com/Wolgou/Leonida-Fire-Camp/raw/refs/heads/main/Leonida_Campfire_v0.3.0.zip)**

## Standalone in-game menu

- **F9** opens or closes the campfire menu directly on the HUD.
- **Up / Down** selects a row, **Enter** activates it, and **Escape** closes the menu or cancels rebinding.
- Place or remove the campfire from the menu, or use **F7 / F8** by default.
- Select the menu, place, or remove shortcut and press any supported key. 74 choices (F1–F24, A–Z, digits, numpad and Page Up/Down, Home/End). Settings persist, duplicate bindings are rejected, and defaults can be restored.
- Fixed recovery shortcut: **Ctrl + Shift + F9**. If F9 conflicts with your runner, rebind it to Page Up or another unused key.
- ViceHook uses native Lua HUD drawing; VISE requires an enabled compatible HUD overlay. VISE does not block game keyboard inputs while the menu is open.

Choose one edition. ViceHook 0.31.0+ uses native Lua; VISE requires tracked object creation extensions. See [French guide](README_FR.md), [test report](RAPPORT_TESTS.md) and [technical sources](SOURCES.md).

## Status

41 simulated tests passed; the menu, rendering and game integration have not been tested inside GTA VI. Flame rendering and loader compatibility remain experimental. Offline story mode only.

Previous archives: [v0.2.0](Leonida_Campfire_v0.2.0.zip) · [v0.1.0](Leonida_Campfire_v0.1.0.zip).
