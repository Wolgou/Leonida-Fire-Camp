# Leonida Campfire v0.18.0 — prototype expérimental

Date : 26 décembre 2026. Cible : GTA VI **build 1.0.2.1, mode histoire hors ligne uniquement**.
Le dépôt conserve les anciennes éditions autonomes et le code source. Le ZIP Kerosene reste en v0.15.0. Aucun chargeur fourni.

## Coucher et téléphone • v0.18.0

**Mise à jour indispensable pour les mouvements de caméra.** Fermer le jeu et remplacer `scripts/leonida_campfire.luau` et `plugins/Leonida_camera.asi` dans les dossiers VISE correspondants. Ne pas installer rvcamp.dll pour ce mod. La caméra requiert VISE ABI 1.10. Sans l’extension caméra, les interactions du tapis fonctionnent avec la vue habituelle.

1. Installer le camp avec L3 + ← ou F7. Il faut posséder le sac du magasin pour voir le tapis.
2. Choisir **Utiliser le couchage → Se reposer**. La caméra se rapproche pendant le coucher. Sélectionner **Telephone** pour demander la pose allongée avec le portable et un cadrage rapproché. **Ranger le telephone** revient au repos. On peut aussi démarrer directement par **Consulter le telephone**.
3. Depuis les deux poses, choisir **Dormir**, régler la durée et confirmer. L’heure de réveil affichée entre parenthèses est une estimation lors de la sélection, si la lecture de l’horloge est disponible. La pose change puis la caméra prend du recul pour cadrer le camp. Après cinq secondes de sommeil confirmé, le mod applique le fondu, avance l’heure et rend la caméra au jeu. Un changement de pose peut être visible selon la version. Échap ou la commande contextuelle permet d’annuler avant le saut d’heure.
4. Si un mur ou un arbre masque le tapis, choisir un emplacement dégagé ou désactiver **Caméra de repos** dans Équipement et options.

Cette mise en scène originale reprend le principe de [Sleeping Around – RV Camper](https://github.com/sjackp/sleeping-around-rv-camper) de sjackp, dont les sources ne sont pas publiques. Les poses sont des scénarios du jeu. Le téléphone montre une animation, sans applications interactives. La cinématique des résidences, le bonus de repos et le rétablissement de la fatigue ne sont pas intégrés. Aucun essai dans GTA VI.

## Cuisine au feu et couchage • v0.17.0


1. Ouvrir F9 ou LS / L3 + →, puis **Équipement et options → GPS : magasin de camping**. Au magasin, ouvrir **Provisions**. Le lot de trois légumes coûte 6 $ et celui de deux poissons 10 $ en argent du jeu. Ils ne font pas partie du kit de camping.
2. Debout près du feu ou de la chaise, sélectionner **Cuisiner**. Choisir **Légumes grillés** (deux légumes) ou **Papillote** (un poisson et un légume). Le réchaud est facultatif. Rester à moins de 3 m pendant quatre secondes. La cuisson utilise un compteur, sans animation de gril. Annuler ou quitter la zone conserve les ingrédients.
3. Choisir **Cuisiner → Manger** pour consommer une portion. Après trois secondes de pose confirmée, le mod demande au jeu jusqu’à 15 points d’endurance pour les légumes et 30 pour la papillote, dans la limite du maximum. Si l’endurance est pleine ou si l’animation échoue, la portion reste disponible. Les ingrédients et les plats sont sauvegardés dans le stock du mod, partagé entre les protagonistes. Consulter **Équipement et options** pour les quantités.

**Chaise.** Une fois assis, seule la commande **Se relever** reste affichée. La musique en cours peut continuer. Régler la station à la boombox ou dans les options, debout.

**Herbe.** Le mod demande au jeu d’activer la collision du tapis. Le coussin reste sans collision pour laisser la tête se poser. La végétation peut traverser les objets, même solides. Dans les herbes hautes, activer **Équipement et options → Couchage surélevé**, puis ranger et recréer le camp. La surélévation totale demandée passe de 10 à 22 cm. Désactiver cette option sur sol nu si le tapis flotte.

## Commandes directes • édition VISE 0.18.0

Aucune page du mod dans le menu VISE ni dans Pause. VISE reste nécessaire pour exécuter le script et les interactions du jeu. Pour mettre à jour, quitter le jeu puis remplacer **les deux fichiers**, y compris l’ancien Leonida_camera.asi qui enregistrait le raccourci Pause. Si tu ne veux pas de caméra, retirer cet ASI. Recréer le camp pour appliquer les changements.

| Action | Clavier par défaut | Xbox / PlayStation |
|---|---|---|
| Installer | F7 | Maintenir LS / L3 puis ← |
| Ranger | F8 | Maintenir LS / L3 puis ↓ |
| Menu indépendant | F9 | Maintenir LS / L3 puis → |
| Naviguer | Flèches | Croix directionnelle |
| Valider | Entrée | A / Croix |
| Retour | Échap | B / Rond |

Appuyer sur le stick gauche et le maintenir enfoncé, puis utiliser la croix directionnelle. Relâcher le stick après la commande. Les raccourcis directs fonctionnent menu fermé. Ouvrir **Équipement et options** sur la dernière ligne pour la chaise, le magasin, la radio, les invités et la caméra. Le menu indépendant nécessite le HUD actif. Les anciennes touches personnalisées restent enregistrées. Ctrl + Maj + F9 permet de retrouver le menu. Si le jeu reconnaît la manette mais pas le raccourci, vérifier que VISE expose pad_is_down et pad_just_pressed. Les boutons affichés à proximité du feu utilisent GameUI et peuvent fonctionner indépendamment.

**Sommeil.** Près du tapis ou du feu, choisir Dormir. Régler la durée de 1 à 12 h avec + 1 h et - 1 h, puis confirmer **Dormir N h**. Le premier choix est 6 h. Dans le menu indépendant utiliser gauche et droite sur Dormir. Depuis Se reposer, la pose sur le dos est conservée pendant le choix. Le mod utilise des scénarios, sa caméra et un fondu. Il ne lance pas la cinématique des lits des résidences et ne réinitialise pas la fatigue.

**Coussin.** La couverture pliée est abaissée de 13 cm par rapport à son ancien placement sur terrain plat et décalée de 9 cm vers le bout du tapis. Le mod tente un ajustement après 1,6 s de pose confirmée selon la position de la tête. Si la mesure est absente ou incohérente, le placement initial reste en place. Si le visage est encore couvert, activer **Coussin plus bas (-4 cm)** puis ranger et réinstaller le camp. Ces valeurs restent à vérifier en jeu.


**[Guide des deux installations](hybrid/INSTALLATION_FR.md)**. Pour garder la chaise, le tapis, les animations, la radio et les invités, utiliser VISE Hybrid. Pour installer une page dans Kerosene, choisir l’addon simplifié Leonida_kerosene.asi. Installer une seule édition. Les instructions détaillées qui suivent concernent VISE sauf mention contraire.

## Fonctionnement
* F9 : ouvre ou ferme le menu indépendant (touche modifiable).
* F7 : prépare un camp à environ trois mètres devant le joueur, à pied.
* Le sol et la pente sont sondés aux deux points, avec attente du chargement des collisions.
* Le foyer (prop_am_firepit_01a) et le tas de bûches (prop_am_firewood_pile_01a) sont créés séparément et immobilisés après placement au sol.
* Un effet visuel de feu de camp est demandé avec ent_core_amb / ent_amb_fire_campfire, suivi par son identifiant ; une lumière orange vacillante est dessinée à chaque tick.
* F8 : éteint l'effet, supprime uniquement les objets créés par ce mod et libère la demande de dictionnaire PTFX. Un seul camp à la fois.
* Nettoyage automatique à plus de 70 m, à la mort et lors d'un rechargement normal du mod (dans la mesure où les natives restent disponibles).
* Pas de feu de gameplay propagatif, explosion, dégâts volontaires, sauvegarde ou interaction multijoueur. La fumée dépend de l'effet du jeu.

## Réglages après mise à jour

Pour le premier essai, désactiver **Retourner la chaise**, **Assise haute**, **Couchage sureleve** et **Ancienne boombox rouge** dans F9 → Équipement et options. Les anciennes préférences sont conservées. Ranger puis redéployer avec F8 et F7. Le tapis et la couverture sont relevés de 10 cm après leur placement au sol si SET_ENTITY_COORDS_NO_OFFSET est disponible. La pose du personnage suit cette correction. **Couchage sureleve** ajoute 6 cm au prochain camp. Les herbes hautes restent visibles.

## Boombox au camp

Le modèle essayé par défaut est prop_am_radio_01a. **Ancienne boombox rouge** permet de reprendre prop_am_excon_boombox_01a. Le modèle rouge sert aussi de secours si le nouveau modèle est absent du catalogue. Aucun de ces objets n’a été confirmé comme émetteur en jeu ici.

À proximité, choisir **Roue des stations** pour ouvrir la roue du module VISE ui_kit. Sélectionner une station au stick ou à la croix directionnelle, puis confirmer. Les stations sont numérotées par groupes de six. **Suite** passe au groupe suivant. Il s’agit du sélecteur VISE. Je n’ai pas trouvé d’API vérifiée pour ouvrir le menu original de la boombox du jeu. Sans ui_kit ou HUD compatible, les commandes GameUI restent disponibles.

Fermer le jeu et remplacer `scripts/leonida_campfire.luau`. Conserver les données de réglages et d’achats. Recréer le camp. La boombox est incluse gratuitement, éteinte au départ. Le réglage **Boombox au prochain camp** dans VISE permet de désactiver son installation.

1. Approcher du poste posé à droite du foyer (1,65 m à droite et 1,20 m vers le joueur). À moins de 1,15 m du poste, choisir **Boombox → Allumer**.
2. Choisir **Station suivante** ou **Station precedente** pour parcourir les stations déverrouillées. Le numéro affiché correspond à leur ordre après suppression des doublons et de la position OFF.
3. **Reglages → Changer le volume** passe de 50 % à 75 %, 100 %, 25 %, puis 50 % si la native de volume est disponible. **Retour → Eteindre** arrête le poste.
4. Se relever avant de régler la radio. Le menu radio reste accessible près du poste.

Le script utilise uniquement les stations de l’installation locale. Il ne contient aucun enregistrement. Chaque camp repart avec la première station et un volume demandé de 50 %. Le mod demande l’arrêt avant suppression du poste au rangement, à l’éloignement et au rechargement normal.

**Si la radio est silencieuse**, utiliser le diagnostic dans F9 → Équipement et options et relever les lignes `[Campfire] RADIO:` de `vise.log`. Le modèle prop_am_excon_boombox_01a peut ne pas posséder d’émetteur actif sur la build utilisée. **Emetteur refuse** signale un refus d’allumage. **Audio non confirme** indique que l’état ou la station relue après 1,5 s ne correspond pas à la demande. Même une confirmation logique ne garantit pas un son audible. Si une API indispensable ou le modèle manque, le camp reste utilisable sans poste.

## Chaise et couchage

Fermer le jeu, remplacer le script et le module caméra et conserver les données VISE. Ranger le camp puis le recréer avec F8 et F7. Les tentes sont retirées de la boutique et du camp. Une ancienne tente achetée donne accès au couchage sans frais. Les anciens achats restent dans le fichier de données et aucun remboursement automatique n’est effectué.

### S’asseoir face au feu

Activer la chaise dans F9 → Équipement et options. Le siège se trouve 1,45 m devant le joueur et 1,55 m avant le centre du feu. Le dossier a été inversé par rapport à la v0.12.0. Approcher à 1,50 m, choisir **S'asseoir face au feu**. La première tentative demande une approche sans téléportation. La pose vise 44 cm de hauteur et 25 cm vers le feu depuis le centre du siège, soit 22 cm plus en avant et 4 cm plus haut qu’en v0.13.0. Si elle ne démarre pas après 3 s, le script demande une pose inclinée puis, après 3 s supplémentaires, une pose au sol devant la chaise. Une tâche déjà active empêche ces tentatives. **Se relever** ou Échap termine la pause.

**Retourner la chaise** inverse le dossier au prochain déploiement sans tourner le personnage. **Assise haute** ajoute 6 cm à la prochaine pose. Le mod demande la collision de la chaise et du tapis. Si le bassin traverse encore le dossier, ajuster chairForward par pas de 0,03 dans le script, puis recharger. Si le personnage flotte, désactiver Assise haute. Les décalages sont des estimations. Consulter les lignes POSE et BED dans vise.log pour connaître les valeurs demandées au moteur.

### Dormir

Le sac à 35 $ est déployé à 3,20 m à gauche et 65 cm au-delà du feu, à environ 3,88 m du siège. Le tapis pivote de 90° et la couverture est placée à une extrémité. Approcher à 1,35 m du centre et choisir **Utiliser le couchage → Dormir**, puis la durée. Après 5 s de pose confirmée, le mod déclenche un fondu et avance l’horloge. Le mod demande d’abord une approche sans téléportation et la pose de sommeil avec oreiller. Si elle ne démarre pas en 5 s et que le personnage est libre, il essaie une pose sur le ventre. Si les deux échouent sur le tapis, l’heure reste inchangée. Une animation commencée puis interrompue annule le sommeil.

**Sans animation** lance directement ce repos minuté. Le délai de 2 s puis le fondu de 0,5 s permettent d’annuler avant le saut d’heure. Sortir de la zone ou entrer en cinématique annule aussi le repos. Si les deux modèles de tapis sont refusés, utiliser **Dormir** depuis le feu avec le sac en inventaire. Les lignes POSE, BED et SLEEP de vise.log permettent de distinguer les échecs.

- **Se reposer** demande une pose allongée sur le dos. Une fois allongé, sélectionner **Dormir** puis la durée pour passer à la pose de sommeil.
- **Consulter le telephone** lance le scénario de téléphone en position allongée. Le défilement dépend de l’animation. Aucun fil interactif ne s’ouvre.
- **Dormir** propose de 1 à 12 h et le délai avant changement d’heure.
- **Se relever** ou Échap termine la pause. La pause et le téléphone durent au maximum 90 s sans saut d’heure. Le temps normal du jeu continue.

Le menu est créé avec GameUI. Le jeu gère les contrôles et les scénarios. Le menu du lit des résidences et la restauration de la fatigue ne sont pas intégrés. Le sac est représenté par un tapis déroulé ou une natte de secours et une couverture pliée selon les modèles disponibles. L’alignement reste à tester sur le terrain. En cas de modèle absent ou de création du couchage refusée, le sommeil reste accessible depuis le feu.

### Avec ton partenaire

Après une invitation, ouvrir **Interagir avec le feu → Avec Jason** ou **Avec Lucia**. L’invité temporaire est orienté vers ta position lors de la création. Se tourner vers lui et choisir **On se pose ?** pour s’asseoir ou **Prendre un verre** pour partager la pause. Si l’invité est toujours dans son scénario assis, le mod lui demande également de boire. Le moteur peut refuser la transition.

Choisir **Discuter** pendant la pause pour lire de courts échanges écrits. Les réponses alternent entre les pauses. **Profiter du calme** ramène à la pause et **Se relever** y met fin. **Se dire au revoir** retire le PNJ temporaire. Ces échanges sans voix sont propres au mod. Les interactions ambiantes du jeu peuvent encore traiter le PNJ en inconnu. Le mod ne modifie ni les données de couple ni les acteurs de l’histoire.

## Leonida Outdoor Supply

1. Fermer le jeu et remplacer le script et le module caméra. Conserver le fichier de réglages. Sauvegarder la partie avant le premier essai.
2. Dans F9 → Équipement et options, sélectionner **GPS : magasin de camping**. Cela remplace la destination GPS par la boutique la plus proche. Laisser **Interaction native pres du feu** activée pour les deux types de prompts.
3. Fermer les menus et approcher à pied à moins de 12 m du point indiqué. Éviter les missions, l'eau et les cinématiques. Au voisinage immédiat d'un feu actif, le feu est prioritaire. Choisir **Rayon camping** puis **Suite** pour parcourir les quatre pages. Les boutons affichés dépendent du jeu.
4. Choisir un article, vérifier le prix, sélectionner **Payer** ou **Annuler**. Le premier bouton de confirmation annule. Les prix sont en dollars du jeu. Quitter la zone avant paiement annule le choix.
5. Les objets achetés sont équipés au prochain F7. Régler leur affichage dans F9 → Équipement et options. F8 range le camp sans perdre les achats permanents.

| Point du catalogue VISE | X | Y | Z |
|---|---:|---:|---:|
| Chuck's Tackle & Shot | -2143,30 | -5533,00 | 5,90 |
| Richardson Hunting Supplies | -5566,50 | -1448,40 | 41,30 |
| Rusty Willis Jr. Hunting Supplies | -3150,60 | 6956,70 | 139,80 |

Le mod ajoute une interaction GameUI autour de ces points. Aucun vendeur ou catalogue natif du jeu n’est modifié. Les coordonnées désignent les commerces et peuvent se trouver à l’extérieur du bâtiment. Leur accessibilité reste à tester.

| Article | Prix | Utilisation |
|---|---:|---|
| Bois | 8 $ | Un feu en mode réaliste |
| 10 allumettes | 3 $ | Une par feu sans briquet en mode réaliste |
| Briquet | 12 $ | Réutilisable, prioritaire sur les allumettes |
| Sac de couchage | 35 $ | Déploie le couchage et permet le sommeil en mode réaliste |
| Chaise | 25 $ | Assise face au feu |
| Lanterne | 40 $ | Objet avec lumière supplémentaire |
| Réchaud | 55 $ | Décor, sans cuisine |
| Kit complet | 149 $ | Tous les articles ci-dessus, un bois et dix allumettes |

Les provisions sont vendues séparément. Le kit est vendu une fois à prix fixe, sans remise sur les articles déjà acquis. Le **Mode realiste** est désactivé par défaut. En mode libre, le feu et le sommeil restent gratuits, les consommables sont conservés. En mode réaliste, le stock diminue seulement après création du foyer et obtention de l’effet. Le sac est requis pour dormir en mode réaliste. Les achats permanents restent acquis après rangement.

### Argent du jeu et sauvegardes

La caisse utilise le portefeuille du personnage actif via `VISE::_ADD_CASH` sur les installations compatibles. Aucun achat en cas d’API absente ou de fonds insuffisants. Le stock `campgear1` est commun aux deux personnages dans le stockage VISE du script. Il est indépendant des emplacements de sauvegarde du jeu. Recharger une partie plus ancienne ne restaure donc pas le stock correspondant.

Le mod écrit un état provisoire avant le débit et tente un remboursement si la sauvegarde du stock échoue ensuite. Le portefeuille et le stockage VISE ne forment pas une transaction atomique. En cas d’arrêt brutal ou de paiement incertain, les nouveaux achats sont bloqués. Ne pas répéter le paiement. Conserver le fichier de données et vérifier les lignes `[Campfire] SHOP` de `vise.log`, le solde et le champ `pending` avant toute restauration. Le mod ne relance jamais un débit au chargement.

## Tenues, repos et tente

Dans **F9 → Équipement et options**, choisir **Memoriser ma tenue** en jouant le personnage à inviter. Par exemple, habiller Lucia, mémoriser sa tenue, passer à Jason dans la même session, installer le camp et inviter Lucia. Une copie par personnage, consommée à la première tentative d’habillage. Refaire la copie après un rechargement du script. Le mod ne sauvegarde aucune tenue sur disque.

Sans copie mémorisée, le mod essaie de copier la tenue du partenaire déjà chargé si son modèle correspond. En cas d’échec ou si VISE ne fournit pas `_LOAD_OUTFIT_COLLECTION`, le PNJ conserve son apparence générique. Vérifier les lignes `LOOK` de `vise.log`. Le jeu peut ne pas reproduire tous les accessoires, cheveux ou détails physiques.

Prévoir un terrain dégagé autour du feu. Chaque objet est sondé au centre, sans contrôle de tout son volume. En cas de sol inadapté, le mod ignore l’accessoire. Une création refusée peut annuler le camp entier. Au feu seul, le repos commence à la position du joueur.

## Interaction intégrée au jeu via VISE GameUI

**Édition VISE Luau uniquement.** Remplacer l'ancien script par celui de cette archive. Seul l’ASI caméra de cette édition est facultatif.

1. Installer le feu avec F7 ou LS / L3 + ←.
2. S'approcher à 3 m ou moins, à pied, au sec, hors cinématique et hors mission lorsque VISE le signale.
3. Le prompt natif **Interagir avec le feu** s'affiche au niveau du joueur. Appuyer sur la touche indiquée directement par le jeu, selon le périphérique et ses réglages. Il ne faut plus utiliser LB + flèche bas / L1 + flèche bas.
4. Choisir **Dormir**, **Inviter** (Lucia/Jason), **Avec Jason** ou **Avec Lucia** si présent, **Retirer le feu** ou **Fermer**. Régler la durée de 1 à 12 h.

L'interaction utilise `vise.gameui.group`, `group_poll` et `group_close`. Le moteur gère les contrôles contextuels et leurs glyphes sans lecture manette propre au mod. Aucun overlay VISE nécessaire pour ces prompts, contrairement au HUD indépendant F9 et au fondu du repos. Les prompts ne sont pas attachés à l'objet du feu : leur disponibilité est contrôlée par la distance. Ils sont fermés quand le contexte est perdu, le camp retiré ou le script normalement déchargé. La fermeture est réessayée en cas d'erreur transitoire.

- **Sommeil animé** via `lying_ground_sleep_pillow` sur le tapis ou `lying_ground_facedown_sleep` en secours. Voir la section Dormir pour le fonctionnement du repos minuté. Pas de sauvegarde automatique.
- **Inviter Lucia/Jason :** les vrais modèles de protagonistes répertoriés sont `player_story000_00` (Lucia, `0x6B13B6B43F959856`) et `player_story000_01` (Jason, `0xFBF1DAE41545B75D`). Les noms précédents `player_lucia` et `player_jason` identifient les personnages persistants et ne conviennent pas comme clés de modèle. Contrôle du modèle et de l'identité du joueur avant création, protection des acteurs de l'histoire, validation du handle et du modèle retourné, demande de visibilité et scénario `sit_ground` (120 s maximum). Un seul invité temporaire : ne déplace ni ne modifie le véritable compagnon de l'histoire. Les appels et modèles sont documentés, mais leur disponibilité et rendu dans le moteur doivent être testés.
- **Diagnostic :** dans F9 → Équipement et options, sélectionner **Diagnostic : GameUI et invitations**. Chercher dans `vise.log` les lignes Campfire contenant `GAMEUI`, `DIAG` ou `INVITE_`. Le menu affiche aussi **Interaction native pres du feu**, activée par défaut, pour désactiver/réactiver l'interaction. En cas d'absence de GameUI, le menu Extensions et les raccourcis clavier restent disponibles.
- Les prérequis de création suivie VISE restent nécessaires, notamment `VISE::_CREATE_PED_TRACKED` pour les invités. Les tags VISE 0.9.1 et 0.9.10 documentent GameUI mais pas les extensions de création suivie utilisées. Ne pas interpréter la présence du prompt ou d'un menu comme confirmation de spawn.

## Édition native ASI v0.4.0 et sommeil
**Ancienne édition autonome sans page Kerosene :** utiliser le [guide ASI](native/README.md). Copier uniquement le plugin `native/bin/LeonidaCampfire.asi` dans le dossier des plugins de ViceHook où se trouve Kerosene.asi. Aucun Lua requis.

Le menu indépendant F9 comprend **Dormir** : choisir 1, 3, 6 ou 8 heures avec les flèches gauche/droite, Entrée pour confirmer. À 3 m ou moins du camp actif, à pied, au sec, hors cinématique : fondu noir puis avance de l'horloge du jeu, sans animation du personnage ni sauvegarde automatique. Échap annule avant l'avance de l'heure. L’édition VISE v0.18.0 ajoute le scénario animé décrit ci-dessus ; la variante ViceHook Lua reste en v0.3.0.

## Choisir UNE seule édition

| Installation | Fichiers à utiliser | Prérequis |
|---|---|---|
| ASI (ViceHook / Kerosene) | native/bin/LeonidaCampfire.asi | ViceHook compatible avec les exports SDK ; voir guide ASI. Sommeil inclus. |
| VISE (v0.18.0, manette, sommeil animé et invités) | scripts/leonida_campfire.luau | Runtime compatible avec les extensions VISE::_CREATE_OBJECT_TRACKED, _CREATE_RESULT et _CREATE_RELEASE, présentes sur le dépôt main consulté. |
| ViceHook | vicehook/scripts/leonida_campfire/ (dossier entier) | ViceHook >= 0.31.0 avec son runtime Lua 5.4. Ce n'est pas ViceLuau. |

VISE et ViceHook restent deux chargeurs alternatifs : ne pas installer les deux éditions.
**VISE 0.9.1 (20 décembre 2026)** : la version taguée ne documente que la création sans retour du handle. Cette édition du mod refuse de créer si les extensions suivies ne sont pas exposées. Ne pas remplacer ses propres fichiers système avec des binaires inconnus.
**ViceLuau seul** : le pont supporte de nombreuses fonctions VISE, mais pas les extensions de création suivie dans sa documentation actuelle. La variante VISE n'est donc pas annoncée comme compatible ViceLuau. Utiliser l'édition ViceHook Lua si la version est suffisante.

### A — VISE
1. Fermer le jeu, sauvegarder les sauvegardes et la configuration du chargeur.
2. Partir d'une installation VISE déjà fonctionnelle, comprenant vise-luau.asi.
3. Copier le fichier scripts/leonida_campfire.luau de cette archive dans le scripts_dir configuré dans vise.ini (par défaut : scripts/ à la racine du dossier runner VISE).
4. Démarrer en histoire hors ligne, consulter vise.log pour le message [Campfire].
5. Se rendre sur un terrain plat, sec, ouvert, loin des PNJ et véhicules. F9 pour le menu, ou F7 pour installer directement, puis F8 pour retirer (touches par défaut).
6. Si le log affiche « API de creation suivie/PTFX indisponible », la version n'expose pas les extensions nécessaires : arrêter le test au lieu d'appeler directement les natives asynchrones.

### B — ViceHook (Lua natif)
1. Vérifier la version >= 0.31.0, et que le chargeur Lua de ViceHook fonctionne.
2. Dans le dossier mods utilisé par ViceHook (celui qui contient ses plugins), copier le dossier entier vicehook/scripts/leonida_campfire dans scripts/.
3. Vérifier que les fichiers se trouvent à <mods>/scripts/leonida_campfire/main.lua et manifest.ini.
4. Redémarrer et vérifier ViceHook.log. F9, F7 et F8 comme ci-dessus.
5. Les fonctions vh.spawn_object et vh.delete_entity appartiennent à ViceHook Lua ; aucun ViceLuau.asi supplémentaire n'est requis pour cette variante.

## Menu indépendant et touches personnalisables (v0.3.0)

**F9** ouvre ou ferme le menu Leonida Campfire directement dans le jeu, sans ouvrir ViceMenu ni le trainer VISE. Les éditions script présentent les mêmes commandes de base :

| Commande | Utilisation |
|---|---|
| F9 (par défaut) | Ouvrir / fermer |
| Flèches haut / bas | Naviguer entre les lignes |
| Entrée | Exécuter l'action ou commencer la capture d'une touche |
| Échap | Annuler une capture ou fermer le menu |
| Ctrl + Maj + F9 | Accès de secours fixe, même après modification de la touche d'ouverture |

Pour changer une touche, sélectionner « Ouvrir / fermer », « Installer (raccourci) » ou « Retirer (raccourci) », appuyer sur Entrée, puis sur la nouvelle touche. Les doublons sont refusés. Les raccourcis modifiés sont enregistrés pour les prochaines sessions. Le bouton « Réinitialiser les touches » remet F9 / F7 / F8. La capture n'accepte que des touches simples : F1–F24, A–Z, chiffres 0–9, NUMPAD0–9, Page Up, Page Down, Home et End (74 options). Les anciennes touches de la v0.2 sont reprises si valides. Si F9 était une action existante, la touche d'ouverture est choisie parmi les alternatives libres (Page Up en priorité).

Les actions de création et de retrait sont disponibles dans le menu et par leurs raccourcis lorsque le menu est fermé. Le menu ne suspend pas la gestion du camp.

**Conflits externes** : certains runners (VIctory, VODKA, larp) utilisent déjà F9 et d'autres touches de fonction. Choisir Page Up (PAGEUP) ou une autre touche libre si nécessaire. Le mod empêche ses propres doublons mais ne peut pas empêcher un autre mod de réagir à une touche. ViceHook bloque les entrées clavier du jeu pendant l'affichage du menu. Pour VISE, aucune API publique de blocage clavier équivalente n'est utilisée : les entrées peuvent aussi atteindre le jeu. Éviter de configurer le menu en conduisant.

### Si le menu ne s'affiche pas
- VISE : activer le HUD/overlay DX12 du chargeur (enable_overlay = true dans vise.ini). Ce menu utilise le HUD toujours actif, pas le menu du trainer. Le fonctionnement du rendu dépend de la build VISE et de son overlay.
- ViceHook : garder le HUD de ViceMenu actif. L'édition nécessite le runtime Lua natif et ses fonctions vh.draw.
- Sans HUD disponible, les raccourcis directs restent utilisables. La touche de secours réouvre le menu si son HUD est actif.
- Les réglages sont dans le stockage du script : .data/leonida_campfire.json sous le dossier scripts VISE, ou store.json dans le dossier du mod ViceHook. Lorsque le jeu est fermé, sauvegarder ce fichier puis le renommer pour revenir aux réglages par défaut (ne pas toucher aux autres mods). Le mod enregistre les trois touches sous la clé bindings.

## Réglages
En début de chaque fichier : modèles, effet/dictionnaire PTFX, distance, hauteur et taille de l'effet, portée/intensité de la lumière. Pour la taille du foyer, les modèles sont des noms trouvés dans le catalogue ViceHook ; aucune géométrie n'est fournie. Leur aspect, l'origine du pivot et leur chargement réel dépendent de la version des assets. Si le foyer flotte ou si le feu est décalé, essayer une autre variante du catalogue (par exemple prop_am_firepit_03a) ou changer effectHeight après avoir retiré le camp.

## Désinstallation
Utiliser la touche de retrait configurée (F8 par défaut), attendre « Camp nettoye », puis fermer le jeu et retirer uniquement les fichiers installés. Ne pas supprimer les autres mods. Pour VISE, retirer le camp pendant un spawn asynchrone laisse le script attendre le handle exact avant de supprimer l'objet. Ne pas recharger le script à ce moment : si le chargeur disparaît avant le retour, le dernier objet peut subsister. Les natives ne sont pas garanties durant l'arrêt du processus. Si un objet persiste, recharger une sauvegarde propre. Le mod n'écrit pas dans les sauvegardes.

## Limites — à lire avant d'essayer
**Aucun test dans GTA VI.** Le nom de l'effet est bien présent dans un catalogue GTA VI et les signatures sont recoupées avec les sources, mais sa capacité à rendre une flamme visible à la position demandée sur cette build reste expérimentale. Un signalement public Kerosene indique que plusieurs tentatives de rendu de feu/particules n'ont pas abouti sur 1.0.2.1. Le mod peut donc afficher le foyer et la lumière sans flammes visibles, ou annuler la création si le dictionnaire/effet est refusé. Un handle valide ne prouve pas qu'un effet est rendu. Les modèles et leur échelle n'ont pas été visualisés en jeu. Les tests hors jeu ne valident ni la sécurité d'un appel natif dans le moteur ni son rendu. Le mod refuse les fortes pentes et l'eau détectée par les entités ; ce n'est pas un système complet de détection d'obstacles/eau. Sauvegarder avant le test.

## Tests hors jeu
Depuis la racine de l'archive :
    texlua tests/test_mock.lua scripts/leonida_campfire.luau
    texlua tests/test_vicehook.lua vicehook/scripts/leonida_campfire/main.lua
Ou Lua 5.3/5.4 au lieu de texlua. Les tests exécutent les sources avec un faux hôte et de fausses natives ; aucune mémoire du jeu ni aucun fichier du jeu n'est utilisé.

Validation officielle VISE (depuis une copie du dépôt VISE main compatible) :
    python scripts/validate-luau-scripts.py /chemin/vers/leonida_campfire.luau --strict
Compilation Luau officielle :
    luau-compile /chemin/vers/leonida_campfire.luau
Voir RAPPORT_TESTS.md pour les résultats et SOURCES.md pour les références.
