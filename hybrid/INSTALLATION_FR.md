# Leonida Campfire 0.20.0 • VISE Luau

Mode histoire hors ligne, build 1.0.2.1 visé. Version expérimentale testée hors jeu.

## Installation

1. Quitter le jeu. Sauvegarder la partie et déplacer les anciens scripts de camping hors des dossiers chargés. Désactiver la démo Leonida Rest, les éditions ViceHook Lua et Kerosene du camp si elles sont installées.
2. Avec VISE et vise-luau actifs, copier `scripts/leonida_campfire.luau` dans le dossier scripts de VISE. Conserver une seule copie.
3. Pour la caméra de repos, copier `plugins/Leonida_camera.asi` à côté de vise-luau.asi. Ce module facultatif est identique à la v0.18.0 et requiert VISE ABI 1.10. Sans lui, la vue habituelle reste active.
4. Redémarrer en mode histoire. Chercher « v0.20.0 charge » dans vise.log. Installer le camp sur un sol plat et dégagé.

| Action | Clavier | Manette |
|---|---|---|
| Installer | F7 | Maintenir L3 puis ← |
| Ranger | F8 | Maintenir L3 puis ↓ |
| Options | F9 | Maintenir L3 puis → |
| Naviguer | Flèches | Croix directionnelle |
| Confirmer | Entrée | A ou Croix |
| Retour | Échap | B ou Rond |

Les interactions de proximité utilisent les boutons affichés par GameUI. Ctrl + Maj + F9 permet de retrouver le menu si la touche a changé.

## Langue

La détection automatique interroge la langue du jeu toutes les trois secondes quand les natives sont disponibles. Elle accepte les empreintes des codes de langue et une correspondance numérique de compatibilité. Un identifiant inconnu donne l’anglais. Sans réponse de l’API, le mod conserve la langue courante, initialement le français.

Dans F9 → Équipement et options, sélectionner la ligne de langue et valider pour passer à la suivante. L’ordre est auto, fr, en, de, it, es, pt, pl, ru, ko, ja, zh, tr puis auto. Le choix est enregistré dans campLanguage si le stockage est disponible. Les journaux techniques restent en français. Si certains caractères sont absents, essayer l’anglais. Le rendu des polices et les identifiants réels sont à vérifier sur chaque version du jeu.

## Le camp

- Le couchage est fourni dès la première installation. Il n’y a plus de magasin, de tente, de prix ou de combustible à gérer. Les anciens achats ne sont pas remboursés. L’argent du personnage reste intact.
- Activer librement la chaise, la lanterne et le réchaud dans Équipement et options. La radio et le tapis sont activés par défaut pour une nouvelle installation. Ranger puis redéployer le camp pour appliquer les changements de matériel.
- Au feu, choisir Cuisiner puis un plat. Les ingrédients sont gratuits. Une fois la cuisson terminée, choisir Cuisiner → Manger pour consommer une portion si l’endurance le permet. Les plats préparés sont conservés.
- Au tapis, choisir Se reposer → Dormir, régler la durée de 1 à 12 h et confirmer. Relâcher le bouton. La pose en cours est maintenue jusqu’au fondu, même avec le téléphone. Si le jeu refuse la pose, essayer Sans animation. Se reposer seul ne fait pas avancer l’heure. Le téléphone est une animation, la caméra est propre au mod. Les applications et la cinématique des lits ne sont pas incluses.
- Au feu, choisir Inviter. L’invité est temporaire. Selon la disponibilité des tenues dans le jeu, son apparence peut différer du personnage de l’histoire.
- Pour signaler un problème, joindre la ligne [Campfire] language, la version de VISE et les lignes pertinentes de vise.log. Tester l’affichage du menu, la manette, les poses, la radio, la cuisson et le rangement hors mission.
