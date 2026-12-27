# Rapport de validation hors jeu
Date : 26/12/2026. Aucun lancement du jeu, de ViceHook ou de VISE.

## VISE — validateur officiel (main)
~~~
OK: scanned 1 .luau file(s) (36 native name(s), 0 64-bit hash(es)) - 0 error(s), 0 warning(s) [strict]
~~~

## Compilation Luau 0.751
~~~
PASS — compilation Luau
~~~

## Simulation VISE — texlua
~~~
PASS bad slope
PASS cancel pending
PASS create / F8 / duplicate F7
PASS distance cleanup
PASS effect failure rollback
PASS incompatible loader
PASS missing asset timeout
PASS missing ground
PASS missing model
PASS reload active
PASS second spawn failure rollback
PASS spawn refusal
PASS timeout followed by late completion
PASS vehicle refusal
PASS 14/14
~~~

## Simulation ViceHook — texlua
~~~
PASS create duplicate F7 and F8
PASS distance
PASS unload
PASS failure car
PASS failure ground
PASS failure asset
PASS failure fx
PASS failure model
PASS failure spawn
PASS 9/9
~~~

Les mocks vérifient les transitions et le nettoyage logique. Ils n’émulent pas le moteur, la physique, le chargement effectif des modèles, l’ABI native ou le rendu. Le script ViceHook est chargé par Lua 5.3 (texlua), et n’a pas été exécuté dans le runtime Lua 5.4 de ViceHook.

## v0.2.0 — touches personnalisables

Tests simulés supplémentaires, aucun test en jeu.
\`\`\`
PASS bad slope
PASS cancel pending
PASS create / F8 / duplicate F7
PASS custom bindings
PASS distance cleanup
PASS effect failure rollback
PASS incompatible loader
PASS missing asset timeout
PASS missing ground
PASS missing model
PASS reload active
PASS second spawn failure rollback
PASS spawn refusal
PASS timeout followed by late completion
PASS vehicle refusal
PASS 15/15
PASS create duplicate F7 and F8
PASS distance
PASS unload
PASS failure car
PASS failure ground
PASS failure asset
PASS failure fx
PASS failure model
PASS failure spawn
PASS custom bindings
PASS 10/10
\`\`\`

## v0.3.0 — menu HUD indépendant et raccourci modifiable

Validation hors jeu : Luau compilé (0.751), vérification stricte VISE réussie. 41 scénarios simulés (23 VISE, 18 ViceHook). Les tests chargent le code réel avec des interfaces simulées, vérifient le rendu via enregistrement des appels HUD, la navigation et la sauvegarde/relecture des touches. Ils ne valident pas le rendu ou les conflits input en jeu.
~~~
OK: scanned 1 .luau file(s) (36 native name(s), 0 64-bit hash(es)) - 0 error(s), 0 warning(s) [strict]
PASS HUD unavailable direct keys
PASS automatic cleanup while menu open
PASS bad slope
PASS cancel pending
PASS capture cancel, recovery and reset
PASS create / F8 / duplicate F7
PASS create and remove key rebinding
PASS custom bindings
PASS distance cleanup
PASS effect failure rollback
PASS failed persistence reported
PASS incompatible loader
PASS invalid saved bindings repaired
PASS menu rebind and reload
PASS missing asset timeout
PASS missing ground
PASS missing model
PASS reload active
PASS second spawn failure rollback
PASS spawn refusal
PASS standalone menu actions
PASS timeout followed by late completion
PASS vehicle refusal
PASS 23/23
PASS create duplicate F7 and F8
PASS distance
PASS unload
PASS failure car
PASS failure ground
PASS failure asset
PASS failure fx
PASS failure model
PASS failure spawn
PASS custom bindings
PASS standalone menu actions
PASS menu rebind and reload
PASS capture cancel, recovery and reset
PASS automatic cleanup while menu open
PASS HUD unavailable direct keys
PASS create and remove key rebinding
PASS failed persistence reported
PASS invalid saved bindings repaired
PASS 18/18
~~~

## v0.4.0 — nouveau plugin ASI
- Compilation Windows x64 LLVM-MinGW (20261215) réussie, -Werror, -shared -static. PE32+ DLL x86-64. Imports système : KERNEL32.dll, msvcrt.dll. Exports ViceHook chargés dynamiquement ; SHA-256 dans native/SHA256SUMS.txt.
- Contrôleur C++ testé avec faux moteur sous Linux : 16/16 scénarios avec AddressSanitizer et UndefinedBehaviorSanitizer ; LeakSanitizer désactivé car incompatible avec le traceur de l'environnement.
- Scénarios : création/retrait, absence du camp, 6 h et minuit, quatre durées, distance, véhicule/eau, restrictions d'horloge/cinématique, annulation, nouvelle vérification avant changement d'heure, mort pendant repos, déchargement, échec partiel de création, réessai de suppression refusée, capture/conflits/persistance/secours, build incompatible et échec d'avance de l'heure.
- Régression Lua/Luau : 23/23 VISE, 18/18 ViceHook Lua (inchangés v0.3.0).
- Aucun lancement du plugin sous Windows, ni chargement GTA VI / Kerosene. Les tests simulent les natives, pas le moteur. Le rendu du feu, le fondu, l'heure, la compatibilité effective et les interactions avec d'autres plugins restent à vérifier en jeu.

## v0.5.0 — menu VISE et sommeil Luau
- Compilation Luau 0.751 réussie ; validateur strict VISE : 43 noms, 0 erreur, 0 avertissement.
- 24/24 scénarios Lua simulés sans extension ; 31/31 sous Luau avec le véritable menu_bridge.luau de VISE main (module officiel chargé dans un faux hôte). Les 24 précédents sont inclus, pas cumulés.
- Tests supplémentaires : accès au sommeil depuis le HUD, inscription du vrai sous-menu, création/retrait via commandes, quatre durées, déduplication, restrictions et annulation, stockage des raccourcis, réinitialisation, commandes anciennes/étrangères, échec de synchronisation et repli HUD, fonctionnement sans HUD.
- Reproduction : python tests/test_vise_menu.py /chemin/luau /chemin/VISE/scripts/lib/menu_bridge.luau.
- Les autres éditions ne sont pas modifiées. Aucun test in-game : transport de commandes, affichage, comportement de l'heure et spawn effectif restent à valider sur VISE/Bogdy.

## v0.6.0 — interaction manette, scénario de sommeil et invité
- Compilation Luau 0.751 réussie ; validateur strict VISE : 71 noms, 0 erreur, 0 avertissement.
- 27/27 scénarios dans le faux hôte sans extension et 37/37 avec le vrai menu_bridge de VISE main (les 27 sont inclus).
- Nouveaux tests : contextualisation à proximité, navigation manette, annulation du sommeil, refus du scénario sans changement d'heure, invitation du modèle opposé, refus du même modèle, unicité et renvoi de l'invité, nettoyage après retour asynchrone tardif, refus de toucher un acteur protégé.
- Le test simule la confirmation de l'animation et la création du PNJ ; aucun test matériel manette, moteur GTA VI, disponibilité visuelle des modèles ou scénario réellement joué. Versions ASI et ViceHook Lua inchangées.


## v0.6.1 — interaction VISE GameUI
- Compilation Luau 0.751 réussie ; validateur strict VISE : 87 noms, 0 erreur, 0 avertissement.
- 34/34 tests dans le faux hôte sans extension menu et 47/47 sous Luau avec le vrai menu_bridge.luau VISE (les 34 sont inclus). 18/18 tests de régression ViceHook Lua. Les 16 tests ASI v0.4.0 sont inchangés.
- Tests GameUI avec API simulée selon la documentation : proximité, ouverture par sélection native, navigation et retour, choix du sommeil et annulation, invitation, fermeture à l'éloignement, réinitialisation de la génération du bridge, erreur de fermeture transitoire et réessai, API manquante, fonctionnement sans overlay ni API manette.
- Tests invités : clés 64-bit des deux protagonistes, contrôle de type ped, identité du joueur, protection du partenaire/perschar, résultat de création différé, modèle exact, requête de visibilité, renvoi et nettoyage. Les appels natifs sont simulés, pas exécutés dans le jeu.
- À tester en jeu : affichage réel des prompts/glyphes, choix par la manette, animation effective, disponibilité des modèles, apparition du PNJ, effets sur les missions et compatibilité exacte du runtime VISE installé. Aucun lancement GTA VI/Bogdy effectué.

## v0.7.0

Compilation Luau et validation stricte VISE réussies, 106 noms, aucune erreur ni avertissement. 36/36 tests Lua inclus dans 54/54 tests Luau avec menu_bridge. Les simulations couvrent la copie du partenaire chargé, la mémorisation avant changement de protagoniste, le modèle incompatible, les API manquantes, les délais de chargement, la libération au renvoi et au déchargement, la tente optionnelle et son nettoyage, et une interruption du repos après 4,5 s sans changement d’heure.

Les appels natifs sont simulés. Le moteur peut signaler un scénario actif avant la pose couchée. Les 5 s constituent une marge choisie pour cette transition. Rendu des tenues, survie de la collection au changement de personnage, animation visible, position et collisions de la tente restent à vérifier dans GTA VI. Les éditions ASI et ViceHook Lua sont inchangées.

## v0.8.0

Compilation Luau réussie. Validation stricte VISE sur 115 noms, zéro erreur ou avertissement. 46/46 simulations Lua incluses dans 65/65 simulations Luau avec menu_bridge. Les ajouts vérifient les trois zones, le GPS, la fermeture hors zone et en mission, l’annulation, le paiement exact, les fonds insuffisants, les API ou modèles absents, le remboursement simulé, le blocage d’un paiement incertain, la persistance, les doublons, le kit, le rangement, la consommation après allumage et les restrictions de sommeil.

Le portefeuille, le stockage, les coordonnées du joueur et le moteur sont simulés. Aucun paiement réel en jeu, aucun test de collision, d’accès à un commerce ou de rendu dans GTA VI. Les deux autres éditions sont inchangées.

## v0.9.0

Compilation Luau réussie. Validation stricte VISE sur 132 noms sans erreur ni avertissement. 53/53 tests Lua inclus dans 72/72 tests Luau avec menu_bridge. Les simulations couvrent les deux poses sans avance forcée de l’heure, le sommeil minuté, la perte de proximité, la cinématique, le refus du tapis, le rangement pendant la pause, l’orientation de l’invité et les deux parcours de discussion.

Aucun test dans GTA VI. Les poses, le téléphone visible, les textes de groupe, les transitions, la géométrie des accessoires et les interactions ambiantes restent à vérifier sur la build installée.

## v0.10.0

Compilation Luau réussie. Validation stricte VISE sans erreur ni avertissement. 58 tests autonomes inclus dans 77 tests simulés avec le module menu_bridge. Vérification des angles et coordonnées envoyés, des deux tentes sans sac en mode réaliste, du téléphone sur le tapis avec décalage de hauteur, du refus de la pose, de la solution sans animation et de son annulation. Aucun test GTA VI. Les collisions, le pivot de la chaise, la hauteur du siège, le centrage des poses et le rendu restent à vérifier.

## v0.11.0

60/60 tests Lua inclus dans 79/79 simulations Luau avec menu_bridge. Les simulations couvrent deux orientations du joueur, le centrage, la rotation indépendante du dossier, la hauteur, le refus de la pose assise, la suppression des tentes, les achats antérieurs, le kit révisé, la natte de secours et le sommeil sans pose détectée. Elles vérifient les demandes envoyées au moteur. Elles ne mesurent ni la pose affichée ni la fatigue dans GTA VI.

## v0.12.0

Compilation Luau réussie, validation stricte VISE sur 167 noms sans erreur ni avertissement. 66/66 simulations Lua incluses dans 86/86 simulations Luau avec menu_bridge. Essais de la boombox avec doublons et station OFF, navigation circulaire, volume, commandes depuis le siège, arrêt avant suppression, refus du modèle, absence d’émetteur, station refusée, contrôle de station non confirmé et volume indisponible. Aucun son produit dans les tests. La présence d’un émetteur audio sur le modèle, la portée et le volume perçu restent à vérifier en jeu.

## v0.13.0

70/70 tests Lua inclus dans 90/90 tests Luau avec menu_bridge. Validation stricte VISE sur 173 noms et compilation réussies. Les tests simulent ui_kit, les poses, la radio et le déplacement des objets. Ils vérifient le calcul des angles, les deux hauteurs de couchage, le second essai de pose, la sélection dans la roue et sa fermeture à distance. Le modèle radio, les collisions, le rendu des animations et le son n’ont pas été vérifiés dans GTA VI.

## v0.14.0

Compilation Luau réussie. Validation stricte VISE de 174 noms de natives sans erreur ni avertissement. 73/73 tests simulés puis 93/93 avec le pont de menu VISE, dont les tests communs. Vérifications de l’assise sur deux orientations, de la demande de collision, du retrait du préfixe radio, du tapis hors rayon du feu, du maintien de la pose pendant le choix de durée, du scénario de secours et de l’annulation sans saut horaire.

Aucun essai dans GTA VI. Vérifier de profil le bassin et le dossier, la marche vers le tapis, le centrage des épaules et des pieds, les commandes manette et le fondu sur terrain plat puis en pente. Les mocks ne simulent ni le squelette, ni les collisions physiques, ni le rendu des objets.

## v0.15.0

Luau compilé, contrôle VISE strict de 174 noms sans erreur ni avertissement. 75/75 scénarios simulés, 95/95 en incluant le pont VISE. Le test du raccourci simule la demande du menu et la restauration globale. Essais de la caméra activée ou désactivée sur le tapis. Le test C++ simule la table VISE, les tailles des arguments, le refus pendant une autre caméra, le délai de sécurité, le nettoyage et la sélection dans Pause.

Contrôleur du camp C++ 17/17, dont les commandes externes et les quatre durées. Régression ViceHook Lua 18/18. Compilation croisée des deux ASI Windows x64 et contrôle des exports, y compris le manifeste Kerosene. Ces tests ne chargent ni les DLL sous Windows, ni les menus du jeu. Vérifier dans le jeu le lancement, la coexistence des plugins, le retour caméra, le placement, le rendu du feu, le son et les tâches de création Kerosene.

## v0.16.0 • commandes directes

Compilation Luau réussie, contrôle strict VISE de 179 noms de natives sans avertissement ni erreur. 79/79 scénarios Lua et 92/92 avec les tests étendus Luau. Les tests de publication dans le menu VISE ont été retirés avec cette intégration. Couverture des 12 durées, des touches, de la manette simulée, du refus des coordonnées de tête aberrantes et du réglage supplémentaire de hauteur. Test C++ du cycle de la caméra réussi, ASI Windows x64 recompilé sans entrée Pause. Aucun lancement du jeu. À vérifier sur Victory, notamment les conflits éventuels avec les raccourcis du jeu, le placement sur sol irrégulier et les deux protagonistes.

## v0.17.0

Compilation Luau réussie. Validation stricte de 190 noms de natives sans erreur ni avertissement. 86/86 scénarios Lua et 99/99 en comptant les tests étendus Luau. Les tests simulent les achats, la séparation entre matériel et nourriture, les recettes, la conservation des plats après rechargement, les annulations et échecs, le plafond d’endurance, la commande unique sur la chaise, la demande de collision et les deux hauteurs du tapis. ZIP testé et script comparé octet par octet. Aucun essai dans GTA VI. Vérifier surtout les contrôles contextuels, le démarrage du scénario de repas, le gain d’endurance, les collisions et la végétation. L’animation de cuisine et la suppression de végétation ne sont pas implémentées.

## v0.17.1

Compilation et validation stricte réussies, 190 noms de natives, aucun avertissement. 87/87 tests Lua et 100/100 en incluant les tests étendus Luau. Vérification du déploiement par LS + gauche sans HUD, de l’absence de création par gauche seule ou LS + haut et du rangement par LS + bas. Aucun essai dans le jeu.

## v0.18.0

Compilation Luau et validation stricte de 196 noms de natives sans avertissement ni erreur. 90/90 scénarios Lua et 103/103 dans la suite Luau étendue. Tests du passage repos → téléphone → sommeil, du retour à la pose de repos, de l’estimation après minuit et de l’interruption par une autre tâche. Test C++ sur hôte simulé des cadrages, du délai de sécurité, de la caméra déjà occupée et du nettoyage. Compilation Windows x64, exports VISE et contenu ZIP contrôlés. Le rendu, les transitions physiques et le fonctionnement sur Victory restent à tester.

## v0.20.0 • VISE

Compilation Luau réussie. Validation stricte du profil VISE 1.0.2.1 sur 191 natives, sans erreur ni avertissement. 88 tests sous texlua et 101 tests avec la suite étendue Luau, qui inclut les précédents. Les tests de caisse ont été retirés avec le magasin. Les simulations couvrent les 12 langues, une empreinte signée, le changement de langue, la sélection manuelle, le couchage gratuit, le matériel, la cuisine et le sommeil.

La correspondance des langues repose sur les observations publiées dans [NativeQuit](https://github.com/0xAuro/NativeQuit/blob/main/src/lang.rs). Aucune validation dans GTA VI. Vérifier les codes de langue, les glyphes, le cadrage, les poses, la manette et le passage du temps en jeu.

SHA-256 du ZIP : e9449962c6014324dce37a63bf014d729de94a1dc579d62b42ebdca0eed23f75

## v0.20.1 • VISE

Suppression de la cuisine, du réchaud et des effets des repas sur l’endurance. Les anciennes données restent intactes et sont ignorées. Tests des commandes du feu et de la chaise avec les anciens réglages. Compilation Luau réussie, validation stricte de 180 natives sans erreur ni avertissement. 84 tests sous texlua et 97 avec la suite Luau étendue. Aucun essai en jeu.

SHA-256 du ZIP : 14a17c0c22d95bfc5723cca327e807b8d4640388a7bee7745082a0b94734350b

## v0.21.0 • VISE

Compilation Luau et validation stricte de 180 natives sans erreur ni avertissement. 79 tests sous texlua avec simulation et 92 dans la suite étendue Luau avec le [module de VISE](https://github.com/letilav0/VISE/blob/main/scripts/lib/menu_bridge.luau) et des API de jeu simulées. La suite couvre les anciennes touches inactives, les actions et bascules VISE, les combinaisons manette et le sommeil sans GameUI. Exécuter `python tests/test_vise_menu.py /chemin/luau /chemin/scripts/lib/menu_bridge.luau`. L’ouverture de l’interface, la réception de vise.menu.open et les commandes restent à vérifier en jeu.

SHA-256 du ZIP : 0812289cc2519357a4ae12bbc69695aa0b734bca6ab73459bf828c6bb0bfb2f1
