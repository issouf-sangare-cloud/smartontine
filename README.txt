SMARTTONTINE — VERSION GITHUB UNIQUEMENT
========================================

CONTENU DU DOSSIER
- index.html              Application SmartTontine (fichier principal)
- manifest.webmanifest    Configuration d'installation PWA
- sw.js                   Cache hors ligne de l'application
- icon-192.png            Icône Android/PWA
- icon-512.png            Icône PWA haute résolution
- apple-touch-icon.png    Icône iPhone/iPad
- data/.gitkeep           Dossier réservé au fichier de données chiffrées
- .nojekyll               Désactive le traitement Jekyll de GitHub Pages

INSTALLATION SUR GITHUB
1. Ouvrez le dépôt GitHub : issouf-sangare-cloud/smartontine.
2. Téléversez TOUS les fichiers et dossiers de ce paquet à la racine du dépôt.
3. Acceptez le remplacement de l'ancien index.html, manifest.webmanifest et sw.js.
4. Dans Settings > Pages, vérifiez que GitHub Pages publie la branche main et le dossier /(root).
5. Ouvrez https://issouf-sangare-cloud.github.io/smartontine/ puis actualisez la page.

CONFIGURATION DE LA SYNCHRONISATION GITHUB
Dans SmartTontine > Réglages > Synchronisation GitHub :
- Propriétaire : issouf-sangare-cloud
- Dépôt : smartontine
- Branche : main
- Fichier : data/smarttontine.enc.json
- Jeton : créer un Fine-grained personal access token limité au seul dépôt smartontine,
  avec Contents = Read and write et Metadata = Read-only.
- Phrase secrète : choisir une phrase longue (au moins 12 caractères) et la conserver
  en lieu sûr. Utiliser exactement la même phrase sur chaque appareil administrateur.

IMPORTANT — SÉCURITÉ ET LIMITES
- Ne jamais placer un jeton GitHub dans le code source, dans index.html ou dans un fichier du dépôt.
- Le jeton saisi dans l'application est conservé dans la session du navigateur et doit être
  ressaisi après fermeture de la session.
- Les données envoyées dans data/smarttontine.enc.json sont chiffrées avant l'envoi.
  Comme le dépôt GitHub Pages est public, le fichier chiffré peut être téléchargé :
  protégez impérativement la phrase secrète et les appareils administrateurs.
- Ne partagez jamais le jeton GitHub.
- Les modifications hors ligne restent sur l'appareil et attendent le retour d'Internet.
  La synchronisation se fait lorsque l'appareil est connecté et que la session GitHub est active.
- En cas de conflit entre deux appareils, récupérez/comparez les données avant de publier.
- Les liens d'espace membre de cette version sont des relevés instantanés en lecture seule.
  Après une modification, il faut générer et renvoyer un nouveau lien au membre.
- Faites régulièrement une exportation JSON depuis l'application, en complément de GitHub.

AUCUNE CONFIGURATION SUPABASE N'EST REQUISE.
