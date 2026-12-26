# Leonida Campfire

Experimental single-player campfire mod for GTA VI (build 1.0.2.1).

## v0.18.0 • cinematic mat rest and phone

[Installation en français](hybrid/INSTALLATION_FR.md) · [Build guide](hybrid/BUILD.md)

- [VISE Hybrid ZIP](https://github.com/Wolgou/Leonida-Fire-Camp/raw/refs/heads/main/Leonida_VISE_v0.18.0.zip) — replace both the Luau script and the camera ASI. Recline, use the phone animation, then select sleep directly. Original moving camera inspired by [Sleeping Around](https://github.com/sjackp/sleeping-around-rv-camper) by sjackp. No interactive phone apps or stock bed cutscene. Buy supplies, cook grilled vegetables or fish with vegetables, then eat to recover stamina. The mat requests collision and an optional extra lift. Seated radio controls are removed. Use F7 / F8 / F9 or hold LS (L3) and press D-pad left / down / right to place, pack or open options. No trainer page. Includes head-based pillow fitting and a 1–12 hour selector. The original safehouse menu and fatigue reset remain unavailable.
- [Kerosene addon ZIP](https://github.com/Wolgou/Leonida-Fire-Camp/raw/refs/heads/main/Leonida_Kerosene_v0.15.0.zip) — separate Addons page with camp placement, timed rest and removal only. No Luau required.

Source and tests are in this repository. Windows x64 builds, tested offline only. Older instructions below describe previous versions.

## v0.14.0 — separate sleeping area and chair alignment

Replace the VISE script and redeploy. The chair retains collision and the seated pose moves 22 cm forward. Bedding is now about 3.88 m from the seat. Choose **Se reposer → Dormir** to remain lying down while selecting hours through GameUI. Direct sleep on the mat tries two scenarios. Failed animations on the mat no longer skip time automatically. The original safehouse menu is unavailable through the verified interface. Tested offline only.

## v0.13.0 — seating, raised bedding and VISE station wheel

Redeploy the camp. The chair model faces the opposite direction from v0.12.0, with a second seating attempt. The mat and blanket get a 10 cm lift, adjustable to 16 cm. The new radio model is experimental. Select **Roue des stations** near the device for a VISE ui_kit wheel. The original game's boombox menu is unavailable through the verified APIs. Object audio, chair alignment and bedding height require in-game testing. See the [French guide](README_FR.md).

## v0.12.0 — camp boombox

Rebuild your camp and approach the boombox to the right of the fire. Use **Boombox → Allumer** to request playback of unlocked in-game radio stations. Change stations and volume from the device, the camping chair or VISE. Included by default, initially off. No music files are bundled. Actual audio depends on the spawned object having a working radio emitter. This still needs in-game testing. Check RADIO entries in vise.log.

## v0.11.0 — seating and sleep

Redeploy the camp. The chair now sits directly between the player and the fire. Use the VISE controls to flip the chair model or raise the seated pose. A rejected chair pose triggers a ground sitting attempt. Tents have been retired. Previous tent owners get sleeping bag access. The kit now costs $149.

Choose **Utiliser le couchage → Dormir** at the mat. If no animation starts and the player remains free, timed rest takes over. **Sans animation** starts timed rest directly. See the [French guide](README_FR.md) for cancellation and limitations. No in-game testing or native fatigue recovery.

## v0.9.0 — bedside prompts and shared breaks

Buy the sleeping bag or full kit and place a fresh camp. Stand on the mat and select **Utiliser le couchage** to relax, use a lying phone scenario or sleep. GameUI supplies prompts. The mod uses a mat and folded blanket as a bedroll. The phone action plays an animation only. The safehouse sleep menu and fatigue reset are unavailable here.

After inviting a guest, choose **Avec Jason** or **Avec Lucia** at the fire to sit, share a drink, chat through original text prompts or say goodbye. Guest and player remain separate actors. The temporary guest does not acquire story relationship state.

## v0.8.0 — Leonida Outdoor Supply

Choose **GPS : magasin de camping** in the Leonida Campfire VISE menu. Approach the destination on foot within 12 m and select **Rayon camping**. Three store locations use native GameUI prompts. Purchases require confirmation and the VISE cash API. Equipment is shared across characters and saves in script storage. Back up your game and settings before testing.

Optional realistic mode requires fuel and ignition supplies for fires and a sleeping bag for sleep. The bag deploys bedding as of v0.9.0. The stove is decorative. The lantern adds light. Store coordinates, in-game payments and visual results still require testing. See the [French guide](README_FR.md) for prices, locations and recovery notes.

## v0.7.0 — guest outfits and sleep timing

- In the VISE extension menu, select **Memoriser ma tenue** while playing the character you want to invite. Switch characters, place the camp and invite the first character. The outfit copy lasts for one dressing attempt in the same script session. Without it, the script tries the loaded partner of the matching model. Missing outfit APIs or failed streaming can leave the generic appearance. See `LOOK` in vise.log.
- Sleep requires five continuous seconds of scenario detection before the fade and clock change. This does not verify the visible pose.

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

103 Luau simulated scenarios including direct controls, 18 ViceHook Lua regression tests, and 17 ASI controller tests. Not tested in GTA VI or Bogdy. Rendering, gameplay and loader compatibility remain experimental. Offline story mode only.

Previous archives: [v0.12.0](Leonida_Campfire_v0.12.0.zip) · [v0.11.0](Leonida_Campfire_v0.11.0.zip) · [v0.10.0](Leonida_Campfire_v0.10.0.zip) · [v0.9.0](Leonida_Campfire_v0.9.0.zip) · [v0.8.0](Leonida_Campfire_v0.8.0.zip) · [v0.7.0](Leonida_Campfire_v0.7.0.zip) · [v0.6.1](Leonida_Campfire_v0.6.1.zip) · [v0.6.0](Leonida_Campfire_v0.6.0.zip) · [v0.5.0](Leonida_Campfire_v0.5.0.zip) · [v0.4.0](Leonida_Campfire_v0.4.0.zip) · [v0.3.0](Leonida_Campfire_v0.3.0.zip) · [v0.2.0](Leonida_Campfire_v0.2.0.zip) · [v0.1.0](Leonida_Campfire_v0.1.0.zip).
