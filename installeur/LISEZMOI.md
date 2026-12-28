# Installeur du GlobalEye

Un seul fichier, `GlobalEye_Installeur.exe` (.NET 4.8, déjà dans Windows 10 et 11). Il trouve le dossier DCS, installe, met à jour, répare, ouvre la notice et désinstalle.

- **Adresse des fichiers : `installeur/adresse.txt`**, seul réglage. Elle est rangée dans l'exe à la fabrication : la changer demande de refaire l'exe. Tant qu'elle contient `A_REMPLACER`, l'exe ne lit que les paquets posés à côté de lui.
- `outils/fabriquer_installeur.mjs` : fabrique l'exe. `Moteur.cs` = travail, `Fenetre.xaml` et `Fenetre.cs` = fenêtre.
- `outils/publier_version.mjs 0.3.0 "note"` : tout dans `export/installeur/0.3.0/`, à donner de la main à la main.
- `outils/publier_version.mjs 0.3.0 "note" --serveur` : dossier prêt pour un serveur web simple, dans `export/serveur/0.3.0/`. Après l'envoi : la même commande avec `--publiee`, sans les notes. Les versions suivantes ne contiennent que ce qui change. Marche à suivre : `docs/PUBLIER.md`.
- `--github` à la place de `--serveur` : en réserve, paquets en fichiers joints des Releases de GitHub (pas en « pre-release », sinon l'adresse `latest` ne la voit pas).
- Le serveur doit accepter les demandes de morceaux de fichier (en-tête `Range`, réponse 206) : c'est le cas de nginx et Caddy sans réglage.
- Dans `version.json`, un paquet donné par son nom est pris à côté de `version.json` ; une adresse entière est prise telle quelle. Les exe déjà distribués peuvent donc suivre un déménagement : il suffit de laisser à l'ancienne adresse un `version.json` avec des adresses entières.
- L'installeur lit `version.json` à côté de lui et en ligne, et prend la plus récente. Empreinte SHA-256 vérifiée pour chaque fichier. Connexion coupée : quatre nouveaux essais, au fichier où il en était ; relancé, il ne reprend que ce qui manque.
- Il n'écrit que dans `Mods/aircraft/GlobalEye_FR`, `Scripts/Hooks/GlobalEyePasserelle.lua` et `Missions/GLOBALEYE_ESSAI_*.miz`. Un fichier changé par le joueur n'est pas effacé à la désinstallation.
- Missions d'essai : case décochée au départ. Le choix est retenu (les missions notées dans `installation.json`) ; décochée après coup, elles sont retirées si le joueur n'y a pas touché.
- Mise à jour de l'installeur : `version.json` en ligne contient `installeur` (version, taille, empreinte, fichier). S'il est plus récent, la fenêtre le propose, le télécharge, vérifie l'empreinte, prend sa place et se relance ; « Plus tard » passe outre. Numéro : `Infos.cs`, à monter à chaque changement de l'exe. Les exe 1.0 ne savent pas le faire : à retélécharger une fois.
- Essais : `node outils/essai_installeur.mjs`.
- Contrôle sans fenêtre : `--dcs <dossier> --paquets <dossier> --source <adresse ou non> --installer [--missions | --sans-missions] | --outil | --retirer | --etat | --capture <image.png> <pret|cours|fini|retirer|sans>`.
