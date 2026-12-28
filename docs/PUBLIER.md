# Publier une version

- **GitHub** : le code, la page d'accueil, et l'installeur joint à chaque Release.
- **Serveur du projet** : les fichiers du mod (`version.json` et les paquets `.gepak`), dans un dossier web simple en HTTPS.

Dans les commandes, remplacer `0.3.0` par la version, `SERVEUR` par l'accès SSH et `DOSSIER` par le dossier du site. Se placer à la racine du projet.

## Une fois : l'adresse
1. Écrire l'adresse de `version.json` dans **`installeur/adresse.txt`** (ligne `https://A_REMPLACER/…`). C'est le seul réglage.
2. Côté serveur, rien de spécial : servir un dossier. Exemple nginx, à placer dans le site déjà en HTTPS :

```nginx
# DOSSIER = PARENT/globaleye
location /globaleye/ { root PARENT; }
location = /globaleye/version.json { root PARENT; add_header Cache-Control "no-cache"; }
```

Trafic : 1,7 Go par première installation, donc 1,7 To pour 1000 joueurs. À comparer au forfait du serveur.

## À chaque version
1. Contrôler : `node outils/github/verifier_depot.mjs`, les essais hors jeu, puis un vol. Compléter `CHANGELOG.md` et écrire `docs/NOTES_VERSION_0.3.0.md`.
2. Fabriquer :
```
node outils/fabriquer_installeur.mjs
node outils/publier_version.mjs 0.3.0 "Nouveauté 1" "Nouveauté 2" --serveur
```
3. Envoyer sur le serveur, **la liste en dernier** (sinon un joueur peut demander un paquet pas encore arrivé) :
```
scp export/serveur/0.3.0/1_paquets/*.gepak SERVEUR:DOSSIER/
scp export/serveur/0.3.0/2_manifeste/version.json SERVEUR:DOSSIER/version.json.nouveau
ssh SERVEUR "mv DOSSIER/version.json.nouveau DOSSIER/version.json"
```
4. Vérifier : la réponse doit être `206`, puis installer dans un dossier d'essai (il doit contenir `Config/options.lua`).
```
curl -s -o /dev/null -w "%{http_code}\n" -r 0-99 https://ADRESSE/globaleye/GlobalEye_0.3.0_1.gepak
export/serveur/0.3.0/3_github/GlobalEye_Installeur.exe --dcs D:\ESSAI\DCS --installer
```
5. Noter la version comme publiée. La suivante ne contiendra que ce qui change :
```
node outils/publier_version.mjs 0.3.0 --serveur --publiee
```
6. Créer la Release avec l'installeur, **à chaque version même s'il n'a pas changé** : le lien de la page d'accueil pointe vers la dernière.
```
gh release create v0.3.0 export/serveur/0.3.0/3_github/GlobalEye_Installeur.exe --target main --title "GlobalEye France 0.3.0" --notes-file docs/NOTES_VERSION_0.3.0.md --latest
```

- Tant que le dépôt est privé, l'installeur est aussi sur le serveur (`DOSSIER/GlobalEye_Installeur.exe`) : le renvoyer par `scp` quand il change.
- Ne jamais refaire un numéro déjà publié : en prendre un nouveau.
- Sur le serveur, garder les paquets que l'outil affiche à la fin ; les autres peuvent être effacés.
- Le dossier `1_paquets` contient aussi `GlobalEye_Installeur_<numéro>.exe` : c'est lui que les installeurs déjà distribués téléchargent pour se mettre à jour. L'envoyer avec les paquets, avant `version.json`.
- Revenir en arrière : remettre l'ancien `version.json`. Un joueur déjà à jour verra « Revenir à la … » seulement si les paquets sont à côté de l'installeur ; sinon il attend la version suivante.

## En réserve : tout sur GitHub
Limites de GitHub (docs.github.com, lues le 28/12/2026) : moins de 2 Gio par fichier, 1000 fichiers par Release, pas de limite de total ni de bande passante. Nos paquets font 1,4 Go au plus.
1. Dans `installeur/adresse.txt`, mettre la ligne GitHub à la place de l'autre, refaire l'installeur.
2. `node outils/publier_version.mjs 0.4.0 "note" --github --complet`, puis `gh release create v0.4.0` avec **tous** les fichiers de `export/installeur/0.4.0/`, jamais en « pre-release ».
3. `node outils/publier_version.mjs 0.4.0 --github --publiee`. Garder les anciennes Releases : leurs paquets servent encore.
4. Copier ce `version.json` à l'ancienne adresse du serveur : les installeurs déjà distribués suivront.

Tant que le dépôt est privé, ces liens répondent 404 à tout le monde.

## Passage en public : une seule fois
Avant : fusionner les branches utiles dans `propre-1.1`, tout committer, choisir la licence (`docs/LICENCE_A_CHOISIR.md`).

1. Copie propre de l'historique. Le vrai dépôt n'est que lu ; finir sur « Contrôle bon ».
```
node outils/github/nettoyer_historique.mjs D:/DEVELOPPEMENT/GLOBALEYE-DCS D:/DEVELOPPEMENT/GLOBALEYE-PUBLIC propre-1.1:main
node outils/github/verifier_depot.mjs D:/DEVELOPPEMENT/GLOBALEYE-PUBLIC
```
2. Mettre l'ancien dépôt de côté, privé, puis en créer un neuf sous le même nom. Un simple envoi forcé laisserait les anciens commits lisibles par leur numéro.
```
gh repo rename SAAB-GlobalEye-DCS-MOD-prive -R onlyelo/SAAB-GlobalEye-DCS-MOD --yes
gh repo create onlyelo/SAAB-GlobalEye-DCS-MOD --private
git -C D:/DEVELOPPEMENT/GLOBALEYE-PUBLIC remote add origin https://github.com/onlyelo/SAAB-GlobalEye-DCS-MOD.git
git -C D:/DEVELOPPEMENT/GLOBALEYE-PUBLIC push -u origin main
```
3. Relire la page d'accueil sur GitHub, encore privée. Faire les réglages ci-dessous.
4. Rendre public :
```
gh repo edit onlyelo/SAAB-GlobalEye-DCS-MOD --visibility public --accept-visibility-change-consequences
```
5. Étapes 3 à 6 de « À chaque version ».
6. Continuer le travail sur l'historique propre, dans le dossier habituel (les gros fichiers ignorés par git ne bougent pas) :
```
git remote set-url origin https://github.com/onlyelo/SAAB-GlobalEye-DCS-MOD-prive.git
git remote add public https://github.com/onlyelo/SAAB-GlobalEye-DCS-MOD.git
git fetch public
git switch -c main public/main
```
Ensuite n'envoyer que `main` vers `public`, jamais les anciennes branches.

## Réglages du dépôt
`D` = `onlyelo/SAAB-GlobalEye-DCS-MOD`.

| Réglage | Conseil | Commande ou endroit |
|---|---|---|
| Description | « Avion de guet GlobalEye, version française, pour DCS World. Projet de fans, non officiel. » | `gh repo edit D --description "…"` |
| Sujets | dcs-world, dcs-mod, flight-simulator, aircraft, awacs, lua, cpp | `gh repo edit D --add-topic dcs-world,dcs-mod,flight-simulator,aircraft,awacs,lua,cpp` |
| Branche par défaut | `main` | faite par le premier envoi ; sinon `gh repo edit D --default-branch main` |
| Tickets | oui | `gh repo edit D --enable-issues` |
| Discussions | oui, pour les questions | `gh repo edit D --enable-discussions` |
| Wiki, projets | non | `gh repo edit D --enable-wiki=false --enable-projects=false` |
| Effacer les branches fusionnées | oui | `gh repo edit D --delete-branch-on-merge` |
| Recherche de clés, blocage à l'envoi | oui, une fois public | `gh repo edit D --enable-secret-scanning --enable-secret-scanning-push-protection` |
| Signalement privé d'une faille | oui, une fois public | `gh api -X PUT repos/D/private-vulnerability-reporting` |
| Protection de `main` | ni effacement ni envoi forcé, une fois public | Settings, Rules, Rulesets, New branch ruleset : cible « Default branch », cocher « Restrict deletions » et « Block force pushes ». Disponibilité sur le forfait gratuit à constater sur place |
| Actions | coupées tant que rien ne sert | Settings, Actions, General, « Disable actions » |
| Image de partage | `docs/notice/img/vues/v09_nez.jpg` | Settings, General, Social preview |

Contrôle automatique, prêt mais pas actif : `.github/en_reserve/verifier.yml`. Pour l'activer, le déplacer dans `.github/workflows/` et autoriser les Actions.
