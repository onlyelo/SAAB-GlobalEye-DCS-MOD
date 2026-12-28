# Installeur du GlobalEye

Un seul fichier, `GlobalEye_Installeur.exe` (.NET 4.8, déjà dans Windows 10 et 11). Il trouve le dossier DCS, installe, met à jour, répare, ouvre la notice et désinstalle.

- `outils/fabriquer_installeur.mjs` : fabrique l'exe. `Moteur.cs` = travail, `Fenetre.xaml` et `Fenetre.cs` = fenêtre.
- `outils/publier_version.mjs 0.3.0 --complet "note"` : fabrique les paquets dans `export/installeur/0.3.0/`. Pour donner le mod de la main à la main, envoyer tout ce dossier.
- En ligne : `gh release create v0.3.0` avec les fichiers de ce dossier (pas en « pre-release », sinon l'adresse `latest` ne la voit pas), puis `publier_version.mjs 0.3.0 --publiee`. Les versions suivantes, faites sans `--complet`, ne contiennent que ce qui change ; garder les anciennes publications, elles servent encore.
- L'installeur lit `version.json` à côté de lui et dans la dernière publication du dépôt GitHub, et prend la plus récente. Dépôt privé : seul le fichier local marche.
- Il n'écrit que dans `Mods/aircraft/GlobalEye_FR`, `Scripts/Hooks/GlobalEyePasserelle.lua` et `Missions/GLOBALEYE_ESSAI_*.miz`. Un fichier changé par le joueur n'est pas effacé à la désinstallation.
- Contrôle sans fenêtre : `--dcs <dossier> --paquets <dossier> --source <adresse ou non> --installer | --retirer | --etat | --capture <image.png> <pret|cours|fini|retirer|sans>`.
