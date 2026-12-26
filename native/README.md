# Leonida Campfire 0.4.0 — ASI Windows x64 (expérimental)

Édition indépendante de Kerosene et de Lua : elle appelle le SDK C++ de ViceHook via les exports de ViceHook.dll. Conçue pour cohabiter avec Kerosene utilisant une version compatible de ViceHook (0.28.1 ou ultérieure à privilégier ; contrôle des exports à l'exécution). Aucun besoin de ViceMenu Lua, ViceLuau ou VISE. Aucun chargeur fourni. Cible GTA VI 1.0.2.1, mode histoire hors ligne uniquement. Compatibilité réelle non testée.

## Installation
1. Fermer le jeu. Sauvegarder ses sauvegardes. Vérifier que ViceHook et Kerosene sont déjà opérationnels.
2. Désinstaller les variantes précédentes du mod (ne pas cumuler).
3. Copier uniquement `bin/LeonidaCampfire.asi` dans le dossier chargé par ViceHook où se trouve Kerosene.asi. Ne remplacer ni ViceHook.dll ni Kerosene.asi.
4. Redémarrer. Vérifier ViceHook.log pour le message [Leonida Campfire]. Si la version ou les exports requis sont incompatibles, ne pas forcer.
5. F7 : créer, F8 : retirer, F9 : ouvrir le menu. Entrée pour valider ; flèches haut/bas pour naviguer, gauche/droite pour changer la durée de repos. Échap : fermer/annuler. Ctrl+Maj+F9 : accès de secours. Les trois raccourcis sont configurables (74 choix) et stockés dans LeonidaCampfire.ini à côté de ViceHook.dll.

## Dormir
Installer le camp, attendre qu'il soit actif, puis s'approcher à 3 m ou moins, à pied et au sec. F9 > Dormir, gauche/droite pour choisir 1, 3, 6 ou 8 heures (6 h par défaut), Entrée. Un fondu noir HUD de 0,5 s précède l'avance de l'horloge du jeu, puis le HUD disparaît progressivement (0,5 s). Échap avant le changement d'heure annule le repos. Le camp reste installé. Si le personnage meurt, quitte le camp ou si la native/cinématique empêche le repos, le temps n'est pas avancé. Pas d'animation de sommeil, de récupération de santé, de sauvegarde automatique, ni de changement de météo forcé. La logique du jeu peut imposer ses propres restrictions d'heure. Aucun test sur le moteur.

## Compilation
Sources originales dans src/. Pas de SDK externe à télécharger pour compiler : les déclarations ABI utilisées sont locales, et les fonctions sont résolues dynamiquement.
Depuis native/ avec LLVM-MinGW Windows x64 :
```sh
x86_64-w64-mingw32-clang++ -std=c++20 -Os -Wall -Wextra -Wpedantic -Werror -shared -static -s -o bin/LeonidaCampfire.asi src/plugin.cpp
```
Tests du contrôleur sous Linux (GCC) :
```sh
g++ -std=c++20 -Wall -Wextra -Wpedantic -Werror tests/test_campfire.cpp -o /tmp/campfire-tests
/tmp/campfire-tests
```
Le binaire fourni est un PE32+ x86-64 non signé. Ne pas désactiver son antivirus. Contrôler son SHA-256 (SHA256SUMS.txt) ou compiler soi-même. Il n'a pas été chargé/exécuté sous Windows ni dans GTA VI. Pour désinstaller, retirer le camp avec F8, fermer le jeu puis supprimer uniquement LeonidaCampfire.asi (et éventuellement son INI).
