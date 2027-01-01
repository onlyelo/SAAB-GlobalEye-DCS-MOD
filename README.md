# SAAB GlobalEye pour DCS World

![Le GlobalEye au sol](docs/notice/img/vues/v09_nez.jpg)

Un avion de guet pour **DCS World**, en version française imaginée : un gros radar sur le dos, deux pilotes devant, cinq opérateurs derrière. Il ne tire pas. Il voit loin, identifie et prévient les autres.

> **Projet de fans, non affilié à Saab, à Bombardier ni à Eagle Dynamics.** Gratuit. Rien ici ne vaut pour un vrai avion : les performances et les portées sont des estimations, les écrans sont imaginés d'après des photos publiques.
>
> THIS MATERIAL IS NOT MADE OR SUPPORTED BY EAGLE DYNAMICS SA.

*[English summary](#english-summary) at the bottom.*

## En images

| | |
|---|---|
| ![La planche de bord](docs/notice/img/jeu/poste_planche.jpg) | ![Le poste vu vers le copilote](docs/notice/img/jeu/poste_copilote.jpg) |
| Le nouveau poste de pilotage, en jeu | Vu vers le copilote, en jeu |
| ![Plafond et vitre tête haute](docs/notice/img/jeu/poste_plafond.jpg) | ![Poste d'un opérateur](docs/notice/img/jeu/poste_4.jpg) |
| Le plafond et la vitre tête haute, en jeu | Un des cinq postes arrière, en jeu |
| ![Image de la caméra](docs/notice/img/jeu/camera_3.jpg) | ![De face au crépuscule](docs/notice/img/vues/v10_face.jpg) |
| L'image de la caméra, en jeu | Rendu du modèle 3D |
| ![Train avant](docs/notice/img/vues/v11_train_avant.jpg) | ![Feu de bout d'aile](docs/notice/img/vues/v14_feu_bout_aile.jpg) |
| Train avant, rendu du modèle 3D | Feu de bout d'aile, rendu du modèle 3D |
| ![Écran de vol avec relief](docs/notice/img/ecrans/relief_pfd.png) | ![Écran d'un opérateur](docs/notice/img/ecrans/clic_air.png) |
| Écran de vol, relief derrière l'horizon (image de contrôle) | Écran d'un opérateur (image de contrôle) |

## Installer

1. Télécharge **[GlobalEye_Installeur.exe](https://github.com/onlyelo/SAAB-GlobalEye-DCS-MOD/releases/latest/download/GlobalEye_Installeur.exe)** (0,3 Mo).
2. Ferme DCS, ouvre l'installeur. Il trouve le dossier DCS tout seul ; sinon, **Changer…**
3. Clique sur **Installer**, puis lance DCS. L'avion s'appelle **SAAB GlobalEye**.

![L'installeur](docs/images/installeur.jpg)

Windows peut afficher « Windows a protégé votre ordinateur », car l'exécutable n'est pas signé. Vérifie qu'il vient bien de cette page, puis « Informations complémentaires », « Exécuter quand même ».

**D'où viennent les fichiers ?** L'installeur est ici, sur GitHub. Le mod, lui, est lourd : l'installeur va le chercher en HTTPS sur le serveur du projet, environ 2,5 Go la première fois. Il lit d'abord une liste (nom, taille et empreinte de chaque fichier), compare avec ton disque, et ne prend que ce qui manque ou a changé. Chaque fichier reçu est vérifié avec son empreinte. Le code de l'installeur est dans [`installeur/`](installeur/).

**Première sortie :** mission `GLOBALEYE_ESSAI_PISTE` (sur la piste, moteurs en marche) ou `GLOBALEYE_ESSAI_FROID` (tout éteint). Démarrage automatique : Windows gauche + Début.

### Mettre à jour, réparer, désinstaller
- **Mettre à jour** : rouvre l'installeur. Seul ce qui a changé est téléchargé.
- **Réparer** : même bouton, quand le mod est déjà à jour.
- **Désinstaller** : bouton du même nom. Tes touches, tes autres mods et les fichiers que tu as modifiés restent.

L'installeur n'écrit que dans `Parties enregistrées\DCS` : `Mods\aircraft\GlobalEye_FR`, `Scripts\Hooks\GlobalEyePasserelle.lua` et les missions `GLOBALEYE_ESSAI_…`.

### Ce qu'il faut
- Windows 10 ou 11 en 64 bits, et DCS World à jour (essais faits avec la version 2.9).
- 6 Go libres sur le disque de `Parties enregistrées`.
- Aucun module payant. Les missions d'essai sont sur la carte du Caucase, gratuite.
- Mémoire et carte graphique : pas encore mesuré. Les textures sont lourdes (près de 4 Go).

## Ce qui marche

Vu dans DCS, sur un seul PC :
- **Vol** : démarrage à froid, roulage, décollage, approche ILS, atterrissage, arrêt. Pilote automatique, automanette, clavier du FMS.
- **Écrans** : vol, moteurs et alertes, carte avec les vraies cartes aéronautiques du jeu (Caucase), pages des systèmes, vitre tête haute.
- **Postes arrière** : pistes du radar, écoute des radars ennemis, radar du sol avec image fine, caméra orientable avec zoom et suivi, laser (en solo).
- **Avion** : dégâts pièce par pièce, pannes à préparer dans l'éditeur, ailes souples, éclairage de nuit.

## Ce qui est à l'essai

Fait, mais pas encore vérifié dans une vraie partie :
- **Jouer à plusieurs dans le même avion** : un premier vol entre deux PC, beaucoup reste à vérifier.
- **Interphone** par SRS (2.5 au moins) : tout l'avion, cabine arrière ou poste de pilotage. Pas encore entendu à plusieurs.
- **Nouveau poste de pilotage** : vu en jeu de jour, au sol. Restent la nuit, le vol et le démarrage par `ENGINE RUN`.
- **Écrans avant** découpables et **écrans des opérateurs** cliquables ; relief en 3D derrière l'horizon.
- **Caches, broches et cales** au départ à froid, enlevés par l'équipe au sol ; effets des G et du manque d'oxygène.
- **Équipage animé** : clic sur la tasse ou le cigare.
- **Contre-mesures** (leurres, paillettes, brouilleur) et alerte missile.
- **Transpondeur et IFF**, lien avec SRS.
- **Casque** à mettre soi-même, bruits de cabine, équipage visible à l'arrière.
- Cartes aéronautiques de Syrie, du Golfe et d'Afghanistan.

## À plusieurs
- 7 places : pilote, copilote et 5 opérateurs. **Tout le monde installe la même version.**
- Le partage du poste passe par les messages de DCS : ni adresse ni port à régler. Une mise à jour de DCS peut le casser.
- Véhicules et navires sur le radar : il faut que le serveur autorise l'export des objets.
- Le laser ne marche qu'en solo ou chez l'hôte de la partie.

## Aide et documentation
- La notice complète en PDF s'ouvre depuis l'installeur, bouton **Ouvrir la doc**. [La lire ici](docs/notice/GlobalEye_notice.pdf).
- Tuto de la place arrière en PDF : [le lire ici](docs/notice/GlobalEye_tuto_arriere.pdf).
- [Guide du pilote](docs/GUIDE_PILOTE.md) · [Guide des opérateurs](docs/GUIDE_OPERATEURS.md) · [Touches](docs/TOUCHES.md) · [Nouveautés](CHANGELOG.md)
- Pour les curieux : [fonctionnement interne](docs/SYSTEMES.md) · [modèle 3D](docs/FICHE_MODELE.md) · [textures](docs/TEXTURES.md)

## Signaler un problème
Ouvre un [ticket](https://github.com/onlyelo/SAAB-GlobalEye-DCS-MOD/issues/new/choose) et joins `Parties enregistrées\DCS\Logs\dcs.log`, pris juste après le problème.

**Attention, un ticket est public**, et ce journal peut contenir des adresses IP, des pseudos et le nom de ta session Windows. Relis-le et efface-les avant de l'envoyer.

## Crédits

Fonds de carte des postes arrière : altitudes Terrain Tiles (Tilezen / Mapzen, AWS Open Data ; SRTM, GMTED2010, ETOPO1), tracés et villes Natural Earth (domaine public).
- Conception et réalisation : Lucty (onlyelo), avec l'aide de Claude (Anthropic).
- Équipage : personnages faits à partir de MetaHuman (Epic Games).
- Musique du menu : « Spark Inside the Frame », créée avec Suno.
- Export du modèle : outil Blender d'Eagle Dynamics.
- Visionneuse 3D : [three.js](https://threejs.org), licence MIT.
- DCS World est un produit d'Eagle Dynamics. GlobalEye et Saab, Global 6500 et Bombardier sont des marques de leurs propriétaires.

## Licence
**Tous droits réservés, redistribution interdite.** Tu peux installer le mod et jouer avec gratuitement, et en publier des images ou des vidéos en citant l'auteur. Tu ne peux ni le partager ailleurs, ni le modifier pour le publier, ni en réutiliser des morceaux. Texte complet : [LICENSE](LICENSE).

## English summary
**SAAB GlobalEye** is a free, fan-made airborne early warning aircraft for DCS World: 7 playable seats (2 pilots, 5 operators), clickable cockpit, custom flight model, autopilot, FMS, radar tracks, ground mapping radar, steerable camera. Cockpit labels and screens are in English; tooltips, key names and the manual are in French.

**Install:** close DCS, run [GlobalEye_Installeur.exe](https://github.com/onlyelo/SAAB-GlobalEye-DCS-MOD/releases/latest/download/GlobalEye_Installeur.exe), click **Installer**. It downloads about 2.5 GB from the project server the first time, then only what changed. 6 GB of free disk space needed.

**License:** all rights reserved, not open source, no redistribution. See [LICENSE](LICENSE).

**Status:** early version. Shared cockpit had one first flight between two PCs; intercom over SRS and IFF have not been tested in a real session yet. Not affiliated with Saab, Bombardier or Eagle Dynamics. THIS MATERIAL IS NOT MADE OR SUPPORTED BY EAGLE DYNAMICS SA.
