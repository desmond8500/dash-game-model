# Suivi des pages

Chaque écran du jeu, identifié par son `id` dans `core/autoload/pages.gd`.
Le test de fumée échoue si une page enregistrée manque dans ce tableau.

| id | Page | Type | Maquette | État | Notes |
|----|------|------|----------|------|-------|
| `main_menu` | Menu principal | Page | - | 🔧 Intégrée | Version provisoire, maquette à faire |
| `options` | Options | Overlay | - | 🔧 Intégrée | Musique, effets, plein écran (PC) |
| `game` | Jeu (carte isométrique) | Page | - | 🔧 Intégrée | Carte de démo, HUD de debug |
| `pause` | Pause | Overlay | - | 🔧 Intégrée | Reprendre, options, menu |
| `update` | Mise à jour disponible | Overlay | - | 🔧 Intégrée | Notes, téléchargement, installation (Windows) / APK (Android) |
| `splash` | Écran de démarrage (logo) | Page | - | 🔧 Intégrée | Logo provisoire, passable par n'importe quelle touche |
| `inventory` | Sac (inventaire) | Overlay | - | 🔧 Intégrée | Grille d'objets + description ; I / Tab / Y / bouton Sac |
| `dialogue` | Boîte de dialogue | Overlay | - | 🔧 Intégrée | Texte progressif, choix, conditions (JSON) |
| `save_load` | Sauvegarder / charger | Overlay | - | 🔧 Intégrée | 3 emplacements ; Continuer dans le menu |
| `credits` | Crédits | Page | - | 📝 À faire | |
