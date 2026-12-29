# Licence : à choisir par Luke

**Décidé par Luke le 29/12/2026 : choix B, tous droits réservés, redistribution interdite, projet non open source** (fichier `LICENSE`, copié dans `mod/LICENCE.txt`). Ceci n'est pas un avis juridique.

| Choix | Ce que les autres peuvent faire |
|---|---|
| **A. Mixte (conseillé)** | Code (`efm/`, `installeur/`, `outils/`, `scripts/`, `mod/**/*.lua`) sous MIT : réutilisable en citant l'auteur. Modèle, textures, sons, images, notice sous CC BY-NC-SA 4.0 : partage et modification en citant l'auteur, sans argent, sous la même licence |
| B. Tout réservé | Installer et jouer, rien d'autre |
| C. Tout libre (MIT) | Tout, y compris vendre. Impossible pour les personnages, et contraire à la règle « gratuit » de DCS |

Dans tous les cas, **à exclure de notre licence** : les personnages (MetaHuman, Epic), three.js (`visionneuse/lib/`, MIT, déjà avec son texte), les marques.

## À régler avant de rendre public
| Sujet | Problème | À faire |
|---|---|---|
| Caméra native (branche `camera-tgp`) | Appelle des fonctions non documentées de DCS. Le contrat de DCS (3.1) interdit de désassembler ou modifier le programme, sauf pour l'interopérabilité et sans divulguer | Ne pas la mettre dans la première version publique, ou demander à Eagle Dynamics |
| Méthode du SYNTAX Typhoon | Accord annoncé, pas de trace écrite dans le projet | Garder une copie du message d'accord ; créditer dans le README quand la caméra est livrée |
| Personnages MetaHuman | Epic les autorise dans d'autres moteurs ; le contrat de contenu n'autorise la distribution que comme partie intégrante d'un projet, pas en fichiers sources | Livrés seulement dans les `.edm` et `.dds` : jamais de `.blend`. Luke doit lire le contrat « Epic Content License Agreement » |
| Mention demandée par DCS (4.1 e) | Nom **et adresse mail** du créateur dans la description en ligne, phrase « THIS MATERIAL IS NOT MADE OR SUPPORTED BY EAGLE DYNAMICS SA » | Phrase déjà dans le README. Choisir une adresse mail dédiée, pas la personnelle |
| Gratuité (4.1 b) | Ni vente ni dons sans accord d'Eagle Dynamics | Pas de bouton de don |
| Marques | « SAAB » dans le nom du dépôt | Plus prudent : `GlobalEye-France-DCS`. Changer aussi les liens du README |
| Voix d'alarme | Enregistrées avec les voix de Windows ; droit de les diffuser non vérifié | À vérifier, ou refaire avec une voix libre |
| Affiches du poste | Deux images d'origine non notée (`keep_em_flying`, `sky_sweetheart`) | Luke confirme d'où elles viennent, sinon les retirer |
| Exportateur EDM | Prévu pour un usage personnel non commercial | Compatible avec un mod gratuit, à relire |
