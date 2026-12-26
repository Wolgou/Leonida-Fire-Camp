# Références techniques

Sources publiques consultées le 26/12/2026. Les dépôts sont mouvants : snapshots main identifiés par leurs arbres GitHub.

- VISE main, arbre 7dfdc11b2123dc3cf6a613cf1873e6679faa2f30 : https://github.com/letilav0/VISE
- [Guide de modding](https://github.com/letilav0/VISE/blob/main/docs/modding-guide.md)
- [Cookbook Luau](https://github.com/letilav0/VISE/blob/main/docs/luau-cookbook.md) : buffers alignés, handles 16 octets, valeurs v3 retournées séparément, hash MM3 64 bits, création suivie asynchrone.
- [Catalogue de natives](https://github.com/letilav0/VISE/blob/main/profiles/natives.1.0.2.1.json) et [correctifs ABI](https://github.com/letilav0/VISE/blob/main/docs/ragetools-pr-patches.json) ; [index de vérification](https://github.com/letilav0/VISE/blob/main/site/data/natives-index.json).
- [Définitions du SDK](https://github.com/letilav0/VISE/blob/main/sdk/luau/vise.d.luau) et [validateur](https://github.com/letilav0/VISE/blob/main/scripts/validate-luau-scripts.py).
- [Cookbook VISE tag v0.9.1](https://github.com/letilav0/VISE/blob/v0.9.1/docs/luau-cookbook.md) : création simple, sans handle suivi.
- ViceHook main, arbre c6df5f9a864b6bc178147325fc9d7fe557a087d8 : https://github.com/0x000NULL/vicehook
- [Compatibilité ViceLuau](https://github.com/0x000NULL/vicehook/blob/main/docs/luau.md), [port depuis VISE](https://github.com/0x000NULL/vicehook/blob/main/docs/porting/from-vise.md).
- [Création d'entités Lua](https://github.com/0x000NULL/vicehook/blob/main/docs/wiki/lua-spawning.md), [appels et buffers](https://github.com/0x000NULL/vicehook/blob/main/docs/wiki/lua-natives.md), [en-têtes des natives](https://github.com/0x000NULL/vicehook/blob/main/sdk/inc/natives.h).
- [Catalogue de modèles ViceMenu](https://github.com/0x000NULL/vicehook/blob/main/menu/spawnlist.h) : prop_am_firepit_01a = 0x646A358B3DDA9471 ; prop_am_firewood_pile_01a = 0x1DDB3A7468127EE6. Modèles identifiés, non vérifiés visuellement.
- [GTA VI Explorer — Effects](https://six.mics.dev/effects) : ent_amb_fire_campfire, dictionnaire ent_core_amb.
- [Signalement Kerosene #150 — feu/particules](https://git.gtahub.st/github/ACDevkit--Kerosene/issues/150) : risque de rendu absent sur 1.0.2.1.
- [Luau compiler officiel 0.751](https://github.com/luau-lang/luau/releases/tag/0.751).

## Signatures essentielles recoupées

Notation VISE (le pont Lua natif ViceHook utilise des tables Vector3 et des entités typées).

| Appel | Signature | Base |
|---|---|---|
| PLAYER::PLAYER_PED_ID | ->h | SDK |
| ENTITY::GET_ENTITY_COORDS | h,b->v3 | cookbook |
| ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS | h,v3->v3 | en-tête |
| PED::IS_PED_IN_ANY_VEHICLE | h,b,b,b->b | en-tête |
| MISC::GET_GROUND_Z_AND_NORMAL_FOR_3D_COORD | v3,buf,buf->b | index ABI : normal alignée 16 octets |
| STREAMING::IS_MODEL_IN_CDIMAGE | u64->b | correctif ABI |
| VISE::_CREATE_OBJECT_TRACKED | u64,v3,b->u32 | cookbook main |
| VISE::_CREATE_RESULT | u32->i32,h | cookbook main |
| VISE::_CREATE_RELEASE | u32-> | cookbook main |
| ENTITY::PLACE_ENTITY_ON_GROUND_PROPERLY | h,b->b | exemple VISE |
| ENTITY::DELETE_ENTITY | buf-> | cookbook, handle dans buffer |
| STREAMING::REQUEST_NAMED_PTFX_ASSET | u32-> | en-tête |
| STREAMING::HAS_NAMED_PTFX_ASSET_LOADED | u32->b | en-tête |
| GRAPHICS::USE_PARTICLE_FX_ASSET | i32-> | en-tête |
| GRAPHICS::_START_PTFX_LOOPED_AT_COORD | i32,v3,v3,f32,b,b,b,b,i32->i32 | correctif ABI et hash 0x98DF1D7AC33CD18C |
| GRAPHICS::STOP_PARTICLE_FX_LOOPED | i32-> | correctif ABI (2e cellule ignorée ; SDK ViceHook demande encore bool) |
| GRAPHICS::DRAW_LIGHT_WITH_RANGE | v3,i32,i32,i32,f32,f32-> | en-tête |

Ces signatures ne constituent pas une preuve de rendu ou de fonctionnement sur toutes les versions. Les valeurs sémantiques non documentées du démarrage PTFX sont expérimentales (flags false, dernier int 0). Le code source original du mod n'embarque pas les dépôts ni leurs assets.

## Menu indépendant v0.3.0

- [ViceHook — formes et texte HUD](https://github.com/0x000NULL/vicehook/blob/main/docs/wiki/lua-drawing.md) : vh.draw.rect, vh.draw.text, vh.on_frame.
- [ViceHook — clavier, blocage et conflits](https://github.com/0x000NULL/vicehook/blob/main/docs/wiki/lua-keys-and-frames.md) : vh.key_pressed, vh.key_down, vh.block_input. F9 peut être utilisé par certains runners.
- [ViceHook — stockage persistant](https://github.com/0x000NULL/vicehook/blob/main/docs/wiki/lua-settings-and-files.md) : vh.store.get / set.
- [VISE — types Luau](https://github.com/letilav0/VISE/blob/main/sdk/luau/vise.d.luau) : vise.ui.on_hud, viewport_size, draw_rect, draw_text, vise.input.just_pressed, is_down, vise.storage.get / set. Le rendu HUD est séparé du trainer.

## v0.4.0 — ASI natif et sommeil
- [SDK ViceHook main.h](https://github.com/0x000NULL/vicehook/blob/main/sdk/inc/main.h), [types.h](https://github.com/0x000NULL/vicehook/blob/main/sdk/inc/types.h), [nativecaller.h](https://github.com/0x000NULL/vicehook/blob/main/sdk/inc/nativecaller.h) : exports, structures de 16 octets, scriptWait, clavier, dessin, spawnObject, unloadHandlerRegister.
- [Index VISE](https://github.com/letilav0/VISE/blob/main/site/data/natives-index.json) : CLOCK::ADD_TO_CLOCK_TIME 0x88FE2CC95483DAE3, trois i32 (h, min, s), retour void ; CAM::IS_SCREEN_FADED_IN 0x0430B50DC8065BD9, sans argument, BOOL ; _IS_CUTSCENE_PLAYING 0x5729033625EDA6F2, sans argument, BOOL (nom SDK ViceHook VI_IS_CUTSCENE_ACTIVE). Vérification par hash avant appel.
- [LLVM-MinGW](https://github.com/mstorsjo/llvm-mingw/releases/tag/20261215) : toolchain de compilation x64 utilisée.

## v0.5.0 — menu VISE
- [Cookbook main, section 3](https://github.com/letilav0/VISE/blob/main/docs/luau-cookbook.md), [helper officiel menu_bridge](https://github.com/letilav0/VISE/blob/main/scripts/lib/menu_bridge.luau), [types SDK](https://github.com/letilav0/VISE/blob/main/sdk/luau/vise.d.luau) : sync, poll_cmd, add_menu, add_action, add_toggle, set_label, set_toggle, poll, commandes dédupliquées par session/séquence.
- [SDK tag v0.9.10](https://github.com/letilav0/VISE/blob/v0.9.10/sdk/luau/vise.d.luau) : menu documenté mais création suivie non documentée. Contrôle de disponibilité conservé à l'exécution.
- [Catalogue 1.0.2.1](https://github.com/letilav0/VISE/blob/main/profiles/natives.1.0.2.1.json) : les noms canoniques de la variante VISE sont CLOCK::ADD_TO_CLOCK_TIME, CAMERA::IS_SCREEN_FADED_IN et ANIMSCENE::_IS_CUTSCENE_PLAYING. Signatures vérifiées avec l'index deep RE (voir v0.4.0).

## v0.6.0 — manette, animation, invités
- [SDK VISE Luau](https://github.com/letilav0/VISE/blob/main/sdk/luau/vise.d.luau) : pad_connected, pad_is_down, pad_just_pressed et noms de boutons interopérables Xbox/PlayStation.
- [Catalogue de scénarios](https://github.com/letilav0/VISE/blob/main/plugins/vise-menu/src/scenario_catalog.hpp) : lying_ground_facedown_sleep 0xCCB80502, sit_ground 0x74A70E3A.
- [Audit ABI animations/tâches](https://github.com/letilav0/VISE/blob/main/docs/re-deep/ped-flags-anims-tasks-1.0.2.1.md) : TASK::TASK_START_SCENARIO_IN_PLACE_HASH h,u32,i32,b,u32,f32,b-> ; ne pas utiliser TASK_START_SCENARIO_IN_PLACE (pointeur géré). Catalogue/index ABI : TASK::CLEAR_PED_TASKS h,b-> ; SDK ViceHook natives.h : PED::IS_PED_USING_SCENARIO_HASH h,u32->b et PED::IS_PED_USING_ANY_SCENARIO h,b->b.
- [Catalogue assets](https://github.com/letilav0/VISE/blob/main/docs/re-deep/scarlett-1.0.2.1-assets.json) : identifiants protagonistes player_jason, player_lucia, mm3_lo64. Il s'agit d'identifiants vérifiés, pas d'une preuve de spawn comme PNJ. Validation runtime par STREAMING::IS_MODEL_IN_CDIMAGE et IS_MODEL_A_PED (u64->b).
- [Cookbook tracked spawns](https://github.com/letilav0/VISE/blob/main/docs/luau-cookbook.md) : VISE::_CREATE_PED_TRACKED u64,v3,f32->u32, suivi du handle exact, et GET_ENTITY_MODEL modèle 64-bit. SDK ViceHook natives.h : PERSCHAR::_GET_PERSCHAR_INDEX_FROM_PED_INDEX h->h et PED::IS_PED_A_PLAYER h->b pour écarter les acteurs protégés.


## v0.6.1 — interactions contextuelles natives GameUI et correction des modèles
- [Documentation officielle GameUI](https://github.com/letilav0/VISE/blob/main/docs/game-ui-framework.md), [helper GameUI](https://github.com/letilav0/VISE/blob/main/scripts/lib/game_ui.luau), [helper natif](https://github.com/letilav0/VISE/blob/main/scripts/lib/game_ui_native.luau), [implémentation](https://github.com/letilav0/VISE/blob/main/core/src/game_ui.cpp) : groupes jusqu'à quatre choix, ID de groupe, poll 0 (en attente) ou slot 1–4 (consomme le groupe), fermeture explicite ; contrôles contextuels A, X, Y, B gérés par le moteur. La position des groupes est celle du joueur ; le mod impose sa propre condition de proximité. Pas de dépendance à pad_*.
- [SDK VISE Luau](https://github.com/letilav0/VISE/blob/main/sdk/luau/vise.d.luau) et [SDK tag 0.9.10](https://github.com/letilav0/VISE/blob/v0.9.10/sdk/luau/vise.d.luau) : disponibilité, génération, group/group_poll/group_close, mission_flag. Les contrôles de disponibilité sont conservés.
- Correction du catalogue v0.6.0 : les modèles de protagonistes sont player_story000_00 (Lucia, MM3 64-bit 0x6B13B6B43F959856) et player_story000_01 (Jason, 0xFBF1DAE41545B75D). player_lucia et player_jason sont des identifiants persistants, non des clés de modèles de PNJ. Les modèles sont vérifiés au moment de la demande par IS_MODEL_IN_CDIMAGE et IS_MODEL_A_PED. L'édition ne modifie pas les véritables acteurs de l'histoire.
- [Catalogue des natives](https://github.com/letilav0/VISE/blob/main/site/data/natives-index.json), [profil 1.0.2.1](https://github.com/letilav0/VISE/blob/main/profiles/natives.1.0.2.1.json) : ENTITY::GET_ENTITY_MODEL renvoie u64 ; protection du joueur, partenaire et perschar valide ; ENTITY::SET_ENTITY_VISIBLE et SET_ENTITY_ALPHA demandées après validation du PNJ temporaire. Ces signatures documentées ne constituent pas une validation dans le moteur.

## v0.7.0

- [VISE Luau Cookbook, Dressing a Ped From an Outfit Collection](https://github.com/letilav0/VISE/blob/main/docs/luau-cookbook.md#dressing-a-ped-from-an-outfit-collection) décrit les signatures de copie, chargement, interrogation, application et libération. Le script ne libère que ses propres collections. La copie du partenaire nécessite un acteur chargé et le même modèle.
- [Catalogue ViceHook](https://github.com/0x000NULL/vicehook/blob/main/menu/spawnlist.h) répertorie prop_am_camping_tent_s_01a (0x8EF83E9EE18038F0).
- [Wardrobe Shop SDK](https://github.com/letilav0/VISE/blob/main/docs/ui/wardrobe-shop-sdk.md) documente la vente de vêtements. Aucune intégration vérifiée ici pour vendre un objet de camping.

## v0.8.0

- [Catalogue des POI VISE](https://github.com/letilav0/VISE/blob/main/plugins/vise-menu/src/world_poi_catalog.hpp) pour les trois points de chasse et pêche. Rayon de 12 m et prix choisis pour le mod.
- [Cookbook Money](https://github.com/letilav0/VISE/blob/main/docs/luau-cookbook.md#money) pour VISE::_ADD_CASH u32,i64->i64, portefeuille 0x96F2DE61, lecture par delta nul, débit négatif. [Helper GPS](https://github.com/letilav0/VISE/blob/main/scripts/lib/vise_helpers.luau) pour HUD::_SET_NEW_WAYPOINT_AT_COORD avec trois f32 séparés et flags 0.
- [SDK stockage](https://github.com/letilav0/VISE/blob/main/sdk/luau/vise.d.luau) et [modèles ViceHook](https://github.com/0x000NULL/vicehook/blob/main/menu/spawnlist.h) pour prop_am_chair_camping_01a, prop_am_lantern_01a, prop_am_camping_stove_01a et prop_am_camping_tent_l_01b.

## v0.9.0

- [Scénarios VISE](https://github.com/letilav0/VISE/blob/main/plugins/vise-menu/src/scenario_catalog.hpp) pour lying_ground_onback (0xC244946D), lying_ground_onback_cellphone (0x9074D356), sit_ground_drink (0xCC094284), sit_ground et lying_ground_facedown_sleep.
- [Audit VISE du sommeil](https://github.com/letilav0/VISE/blob/main/docs/re-deep/issue-244-sleep-recovery-audit.md) et [API téléphone](https://github.com/letilav0/VISE/blob/main/docs/ui/phone.md). Aucune méthode de récupération de fatigue vérifiée dans cet audit. Aucun appel interne expérimental ajouté.
- [Catalogue ViceHook](https://github.com/0x000NULL/vicehook/blob/main/menu/spawnlist.h) pour mint_yogamat_unrolled_01a, prop_am_mat_bamboo_01a et prop_am_blanket_fold_01a. La composition de ces objets est une approximation visuelle.

## v0.10.0

[VISE, ABI des scénarios](https://github.com/letilav0/VISE/blob/main/docs/re-deep/ped-flags-anims-tasks-1.0.2.1.md) documente TASK_START_SCENARIO_AT_POSITION (h,u32,v3,f32,i32,b,b,u32,f32,b->). [Catalogue](https://github.com/letilav0/VISE/blob/main/plugins/vise-menu/src/scenario_catalog.hpp) pour sit_chair 0xCE2530B4. [Guide des angles](https://github.com/letilav0/VISE/blob/main/docs/modding-guide.md) pour les radians et [SDK ViceHook](https://github.com/0x000NULL/vicehook/blob/main/sdk/inc/natives.h) pour SET_ENTITY_COLLISION et SET_ENTITY_HEADING. Les rayons et décalages du mod sont estimés.

## v0.12.0

- [Catalogue ViceHook](https://github.com/0x000NULL/vicehook/blob/main/menu/spawnlist.h) pour prop_am_excon_boombox_01a. La présence de l’objet ne confirme pas son émetteur.
- [VISE, section 2 sur les radios](https://github.com/letilav0/VISE/blob/main/docs/re-deep/explosions-radio-weapons-1.0.2.1.md) pour GET_NUM_UNLOCKED_RADIO_STATIONS, GET_RADIO_STATION_NAME, _TURN_ENTITY_RADIO_ON/OFF, _CHANGE_ENTITY_RADIO_STATION, _GET_ENTITY_RADIO_IS_ON, _GET_ENTITY_RADIO_STATION et _SET_ENTITY_RADIO_VOLUME. Les commandes ciblent uniquement le handle de l’objet suivi du mod.

## v0.13.0

- [VISE UI Kit](https://github.com/letilav0/VISE/blob/main/docs/ui/kit.md) et [ui_kit_extras](https://github.com/letilav0/VISE/blob/main/scripts/lib/ui_kit_extras.luau) pour la roue de sélection. [API GameUI radio](https://github.com/letilav0/VISE/blob/main/docs/ui/radio.md) pour les limites de l’intégration des stations.
- [Cookbook VISE](https://github.com/letilav0/VISE/blob/main/docs/luau-cookbook.md) pour SET_ENTITY_COORDS_NO_OFFSET. [Scénarios](https://github.com/letilav0/VISE/blob/main/plugins/vise-menu/src/scenario_catalog.hpp) pour itemuse_sit_chair_leanback. [Catalogue ViceHook](https://github.com/0x000NULL/vicehook/blob/main/menu/spawnlist.h) pour prop_am_radio_01a.

## v0.14.0

- [Catalogue VISE](https://github.com/letilav0/VISE/blob/main/plugins/vise-menu/src/scenario_catalog.hpp) pour lying_ground_sleep_pillow (0xCFA764BC).
- [Signature et paramètres](https://github.com/letilav0/VISE/blob/main/docs/re-deep/ped-flags-anims-tasks-1.0.2.1.md) de TASK_START_SCENARIO_AT_POSITION, notamment angle en radians et indicateur tp.
- [Audit du sommeil](https://github.com/letilav0/VISE/blob/main/docs/re-deep/issue-244-sleep-recovery-audit.md) pour les limites de la récupération de fatigue. Aucun appel de script interne conjectural.

## v0.15.0

- [ABI VISE et événements](https://github.com/letilav0/VISE/blob/main/sdk/include/vise.h), [caméra de référence](https://github.com/letilav0/VISE/blob/main/scripts/examples/freecam.luau) et [signatures de caméra](https://github.com/letilav0/VISE/blob/main/docs/re-shards/hud-ui-camera-1.0.2.1.md).
- [API des addons Kerosene](https://github.com/ACDevkit/Kerosene/blob/main/include/kerosene_addon.h), [installation et cycle de vie](https://github.com/ACDevkit/Kerosene/blob/main/docs/ADDONS.md), [exports ViceHook](https://github.com/0x000NULL/vicehook/blob/main/sdk/inc/main.h).

## v0.16.0

- [Entrées manette VISE](https://github.com/letilav0/VISE/blob/main/sdk/luau/vise.d.luau) et [signature de GET_PED_BONE_COORDS](https://github.com/letilav0/VISE/blob/main/docs/re-shards/sweep-ped-entity-player-1.0.2.1.md) h,i32,v3 vers v3. [ViceHook main.h](https://github.com/0x000NULL/vicehook/blob/main/sdk/inc/main.h) documente SKEL_HEAD 0x5226. Les décalages du coussin sont expérimentaux.
- [Audit du sommeil](https://github.com/letilav0/VISE/blob/main/docs/re-deep/issue-244-sleep-recovery-audit.md) pour les limites de récupération. Aucun déclencheur du film de sommeil des résidences vérifié.

## v0.17.0

- [Scénarios VISE](https://github.com/letilav0/VISE/blob/main/plugins/vise-menu/src/scenario_catalog.hpp) pour stand_eat_handheldfood (0xA399EA23).
- [Déclarations VISE](https://github.com/letilav0/VISE/blob/main/plugins/vise-menu/src/natives.hpp) et [exemple ped_companions](https://github.com/letilav0/VISE/blob/main/scripts/examples/ped_companions.luau) pour la lecture et la modification de l’endurance. Les prix et gains sont des choix du mod.

## v0.18.0

- [Sleeping Around – RV Camper, sjackp](https://github.com/sjackp/sleeping-around-rv-camper#source-code) pour la référence fonctionnelle. Aucun code ni binaire du mod tiers repris.
- [Caméra VISE](https://github.com/letilav0/VISE/blob/main/scripts/examples/freecam.luau) et [signatures de caméra](https://github.com/letilav0/VISE/blob/main/docs/re-shards/hud-ui-camera-1.0.2.1.md) pour les déplacements et rotations. [Téléphone VISE](https://github.com/letilav0/VISE/blob/main/docs/ui/phone.md) pour les limites de lancement des applications.
