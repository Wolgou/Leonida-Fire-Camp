# Leonida Campfire

Experimental single-player campfire mod for GTA VI (build 1.0.2.1).

**[Download v0.6.1 ZIP](https://github.com/Wolgou/Leonida-Fire-Camp/raw/refs/heads/main/Leonida_Campfire_v0.6.1.zip)**

## v0.6.1 — native VISE GameUI interaction
- Install the fire, approach it within 3 m on foot and follow the game's native contextual prompt **Interagir avec le feu**. No controller chord, external controller polling or overlay required for this interaction. The game selects the button glyphs.
- Native options: sleep (1/3/6/8 hours, animated scenario), invite Lucia or Jason, dismiss the guest, remove the fire, close. A native cancel prompt is available before the sleep time skip.
- Corrected guest model keys: `player_story000_00` (Lucia) and `player_story000_01` (Jason), not the persistent character identifiers used by v0.6.0. Temporary tracked NPC only, not the actual story companion. Model streaming, spawn and scenario behavior still require in-game testing.
- VISE > Extensions & Custom Menus > Leonida Campfire: **Interaction native pres du feu** toggle and **Diagnostic : GameUI et invitations** (reports to `vise.log`).
- Existing F7/F8/F9 keyboard shortcuts and VISE menu remain available. Install only the new Luau script; other editions are unchanged.

## v0.5.0 — VISE menu integration
- VISE > Extensions & Custom Menus > Leonida Campfire.
- Place/remove camp, sleep for 1, 3, 6 or 8 in-game hours, toggle keyboard shortcuts, configure bindings via the independent HUD menu.
- Uses the official VISE menu_bridge module; fallback to standalone HUD and shortcuts.
- Requires a VISE runtime exposing tracked creation extensions. Menu visibility alone does not establish spawn compatibility. VISE 0.9.1 and 0.9.10 documentation does not expose them; the script refuses unsafe untracked creation.
- Native ASI for ViceHook/Kerosene (v0.4.0) is unchanged. ViceHook Lua v0.3.0 remains available without sleep. Install ONE edition only.

See the [French guide](README_FR.md), [ASI guide](native/README.md), [test report](RAPPORT_TESTS.md) and [technical sources](SOURCES.md).

47 VISE simulated scenarios including the official menu bridge, 18 ViceHook Lua regression tests, and 16 previous ASI controller tests. Not tested in GTA VI or Bogdy. Rendering, gameplay and loader compatibility remain experimental. Offline story mode only.

Previous archives: [v0.6.0](Leonida_Campfire_v0.6.0.zip) · [v0.5.0](Leonida_Campfire_v0.5.0.zip) · [v0.4.0](Leonida_Campfire_v0.4.0.zip) · [v0.3.0](Leonida_Campfire_v0.3.0.zip) · [v0.2.0](Leonida_Campfire_v0.2.0.zip) · [v0.1.0](Leonida_Campfire_v0.1.0.zip).
