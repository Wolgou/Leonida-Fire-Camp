# Leonida Campfire

Experimental single-player campfire mod for GTA VI (build 1.0.2.1).

**[Download v0.6.0 ZIP](https://github.com/Wolgou/Leonida-Fire-Camp/raw/refs/heads/main/Leonida_Campfire_v0.6.0.zip)**

## v0.6.0 — controller interactions, animated sleep & guests
- VISE Luau: near an active fire, press **LB + D-pad Down / L1 + Down** for the contextual menu.
- Sleep uses the catalogued ground sleep scenario, waits for confirmation, then fades and advances the clock. Cancel with B/Circle or Escape.
- Invite a temporary Lucia/Jason lookalike if the corresponding protagonist model is confirmed streamable by the game. One tracked guest at a time, sitting scenario (up to 120 seconds), dismiss or clean up with the fire. Does not move, alter or spawn the persistent story character. Model availability and animation rendering remain untested.
- Menu integration and all previous shortcuts remain available; the ASI and ViceHook Lua variants are unchanged.

## v0.5.0 — VISE menu integration
- VISE > Extensions & Custom Menus > Leonida Campfire.
- Place/remove camp, sleep for 1, 3, 6 or 8 in-game hours, toggle keyboard shortcuts, configure bindings via the independent HUD menu.
- Uses the official VISE menu_bridge module; fallback to standalone HUD and shortcuts.
- Requires a VISE runtime exposing tracked creation extensions. Menu visibility alone does not establish spawn compatibility. VISE 0.9.1 and 0.9.10 documentation does not expose them; the script refuses unsafe untracked creation.
- Native ASI for ViceHook/Kerosene (v0.4.0) is unchanged. ViceHook Lua v0.3.0 remains available without sleep. Install ONE edition only.

See the [French guide](README_FR.md), [ASI guide](native/README.md), [test report](RAPPORT_TESTS.md) and [technical sources](SOURCES.md).

71 simulated scenarios across editions (37 VISE including official menu bridge, 18 ViceHook Lua, 16 ASI controller). Not tested in GTA VI or Bogdy. Rendering, gameplay and loader compatibility remain experimental. Offline story mode only.

Previous archives: [v0.5.0](Leonida_Campfire_v0.5.0.zip) · [v0.4.0](Leonida_Campfire_v0.4.0.zip) · [v0.3.0](Leonida_Campfire_v0.3.0.zip) · [v0.2.0](Leonida_Campfire_v0.2.0.zip) · [v0.1.0](Leonida_Campfire_v0.1.0.zip).
