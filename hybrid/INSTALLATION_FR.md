# Leonida Campfire 0.18.0 • GTA VI solo 1.0.2.1

Choisir une seule édition. Quitter le jeu avant de remplacer les fichiers. Garder une copie de la sauvegarde et des anciens scripts hors des dossiers chargés. Les deux ASI sont compilés pour Windows x64, sans chargeur inclus. Aucun lancement dans le jeu ni sur Victory Bogdy 3.1.1 n’a été effectué.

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

## VISE Hybrid • camp complet

1. Conserver le VISE et le module Luau qui font déjà fonctionner le camp. Remplacer scripts/leonida_campfire.luau. Ne pas dupliquer le script dans un package. Garder les données VISE.
2. Copier Leonida_camera.asi dans le dossier plugins du même VISE, à côté de vise-luau.asi. Dans le dépôt, le binaire se trouve dans hybrid/bin. L’extension demande VISE ABI 1.10 ou plus récent de même version majeure et le bus d’événements. Un ancien VISE peut refuser l’ASI. Le script seul conserve ses fonctions précédentes si la création suivie est disponible.
3. Recréer le camp puis suivre la section Coucher et téléphone.
4. Si le cadrage gêne, désactiver Camera de repos dans Équipement et options. Échap ou Se relever arrête la pose. Ne pas utiliser une autre caméra scriptée en parallèle. Le plugin demande le retour à la caméra normale si les événements du script cessent pendant 1,5 s de ticks. Une coupure brutale du moteur peut empêcher le nettoyage.
Dans vise.log, chercher Leonida puis camera v0.18.0 prete et camera de repos active. La dernière ligne indique que le moteur a accepté les appels. Vérifier visuellement le résultat. Si le chargement échoue, quitter puis retirer uniquement Leonida_camera.asi pour revenir au mode Luau.

## Kerosene • addon autonome 0.15.0 séparé

1. Garder ViceHook et Kerosene actifs. Désactiver les autres éditions du camp, y compris le script VISE, l’ancien LeonidaCampfire.asi et le script ViceHook Lua. Le module de caméra VISE ne sert pas sur cette édition.
2. Copier uniquement Leonida_kerosene.asi à côté de Kerosene.asi et ViceHook.dll. Pour VIctory, le chemin documenté est %LOCALAPPDATA%\victory\mods. Si ton installation diffère, utiliser le dossier qui contient déjà Kerosene.asi.
3. Ouvrir Kerosene → Addons → Leonida Campfire. Choisir Installer le feu sur terrain plat et sec, puis s’approcher à pied à moins de 3 m pour Dormir 1, 3, 6 ou 8 h avec fondu. Annuler le repos agit avant le changement d’heure. Utiliser Retirer le feu avant de désactiver ou recharger les plugins.
4. Si la page manque, vérifier Addon Settings et ViceHook.log. La page utilise l’API 1.0 disponible depuis Kerosene 0.10.0. Le moteur du camp demande aussi les exports ViceHook de création, de dessin, de nettoyage et de natives, ainsi que la version de jeu reconnue par le contrôleur. Vérifier le journal en cas de refus.

Cette édition reprend le camp C++ simplifié avec feu, bûches, lumière, sommeil minuté et nettoyage. Chaise, tapis, animations, caméra, magasin, invités et radio restent dans VISE. Les deux versions ne partagent pas les achats ni les préférences. L’addon se copie manuellement. Il n’est pas publié sur le Workshop.
