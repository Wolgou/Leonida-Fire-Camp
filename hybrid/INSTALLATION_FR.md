# Leonida Campfire 0.21.0 • VISE Luau

Mode histoire hors ligne, build 1.0.2.1 visé. Version expérimentale testée hors jeu.

## Installation

1. Quitter le jeu. Sauvegarder la partie et déplacer les anciens scripts de camping hors des dossiers chargés. Désactiver la démo Leonida Rest, les éditions ViceHook Lua et Kerosene du camp si elles sont installées.
2. Avec VISE, vise-menu et vise-luau actifs, copier `scripts/leonida_campfire.luau` dans le dossier scripts de VISE. Conserver une seule copie.
3. Pour la caméra de repos, copier `plugins/Leonida_camera.asi` à côté de vise-luau.asi. Ce module facultatif est identique à la v0.18.0 et requiert VISE ABI 1.10. Sans lui, la vue habituelle reste active.
4. Redémarrer en mode histoire. Chercher « v0.21.0 charge » dans vise.log. Installer le camp sur un sol plat et dégagé.

## Commandes

Ouvrir VISE avec son raccourci habituel, puis **Extensions & Custom Menus → Leonida Campfire**. Le mod ne crée plus de menu indépendant et ne surveille plus les touches de fonction. Les anciennes affectations de touches sont ignorées.

| Manette | Action |
|---|---|
| L3 + ← | Installer le camp |
| L3 + ↓ | Ranger le camp |
| L3 + → | Demander l’ouverture du menu général VISE |

Maintenir le stick gauche enfoncé, puis appuyer sur la croix directionnelle. L’événement vise.menu.open ne permet pas de choisir automatiquement une sous-page. Il nécessite une version compatible de vise-menu avec son interface active.

Dans la page du camp, utiliser les lignes + 1 h et − 1 h pour régler le sommeil. Les commandes de repos, de chaise et de radio nécessitent la proximité du matériel. Les interactions de proximité GameUI restent disponibles et peuvent être désactivées. Échap permet toujours d’interrompre un repos.

Si la page manque, vérifier la présence du module officiel [scripts/lib/menu_bridge.luau](https://github.com/letilav0/VISE/blob/main/scripts/lib/menu_bridge.luau) de VISE et rechercher « VISE menu_bridge » dans vise.log. Installer une version complète compatible de VISE. Les raccourcis directs de placement et de rangement restent disponibles si le module manque.

## Langue

La détection automatique interroge la langue du jeu toutes les trois secondes quand les natives sont disponibles. Elle accepte les empreintes des codes de langue et une correspondance numérique de compatibilité. Un identifiant inconnu donne l’anglais. Sans réponse de l’API, le mod conserve la langue courante, initialement le français.

Dans VISE → Extensions & Custom Menus → Leonida Campfire, sélectionner la ligne de langue et valider pour passer à la suivante. L’ordre est auto, fr, en, de, it, es, pt, pl, ru, ko, ja, zh, tr puis auto. Le choix est enregistré dans campLanguage si le stockage est disponible. Les journaux techniques restent en français. Si certains caractères sont absents, essayer l’anglais. Le rendu des polices et les identifiants réels sont à vérifier sur chaque version du jeu.

## Le camp

- Le couchage est fourni dès la première installation. Il n’y a plus de magasin, de tente, de prix ou de combustible à gérer. Les anciens achats ne sont pas remboursés. L’argent du personnage reste intact.
- Activer librement la chaise et la lanterne dans la page du camp. La radio et le tapis sont activés par défaut pour une nouvelle installation. Ranger puis redéployer le camp pour appliquer les changements de matériel.
- Au tapis, choisir Se reposer → Dormir, régler la durée de 1 à 12 h et confirmer. Relâcher le bouton. La pose en cours est maintenue jusqu’au fondu, même avec le téléphone. Si le jeu refuse la pose, essayer Sans animation. Se reposer seul ne fait pas avancer l’heure. Le téléphone est une animation, la caméra est propre au mod. Les applications et la cinématique des lits ne sont pas incluses.
- Au feu, choisir Inviter. L’invité est temporaire. Selon la disponibilité des tenues dans le jeu, son apparence peut différer du personnage de l’histoire.
- Pour signaler un problème, joindre la ligne [Campfire] language, la version de VISE et les lignes pertinentes de vise.log. Tester l’affichage du menu, la manette, les poses, la radio et le rangement hors mission.
