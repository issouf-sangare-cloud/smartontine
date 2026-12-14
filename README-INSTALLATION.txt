# SmartTontine — version complète

## Fichiers à déposer à la racine du dépôt GitHub Pages
- `index.html` : application complète.
- `manifest.webmanifest` : configuration d'installation PWA.
- `sw.js` : mise en cache des fichiers de l'application pour le démarrage hors ligne.
- `icon-192.png` : icône de l'application.
- `apple-touch-icon.png` : icône pour les appareils Apple.

## Installation sur GitHub Pages
1. Téléchargez et décompressez l'archive ZIP.
2. Ouvrez le dépôt GitHub qui héberge SmartTontine.
3. Déposez les cinq fichiers directement à la racine du dépôt (pas dans un sous-dossier).
4. Si GitHub demande de remplacer `index.html`, confirmez.
5. Validez avec **Commit changes**.
6. Ouvrez l'adresse GitHub Pages et actualisez la page. Si l'ancienne version reste affichée, fermez puis rouvrez le site ou videz le cache du navigateur.

## Données et fonctionnement
L'application utilise le stockage local du navigateur (`localStorage`). Les données sont donc conservées sur l'appareil et dans le navigateur utilisés. Elles ne sont pas automatiquement synchronisées entre plusieurs téléphones ou navigateurs. Exportez régulièrement les sauvegardes depuis l'application.

Le service worker permet de remettre en cache l'application après une première visite en ligne. L'installation PWA et le service worker nécessitent une adresse HTTPS (GitHub Pages convient).

## Important
- Gardez les cinq fichiers ensemble à la racine du site.
- Ne supprimez pas `manifest.webmanifest`, `sw.js` ou les icônes.
- Les polices externes éventuelles peuvent nécessiter une connexion Internet ; l'application reste utilisable avec les polices de secours.
