# Design et assets

Ce dossier centralise tout ce qui concerne l'identité visuelle et les maquettes. Le jeu n'utilise **jamais** directement ces fichiers : un asset validé est exporté vers `games/<jeu>/art/` (ou `core/ui/` pour l'interface commune).

```
design/
  PAGES.md              Suivi des pages (écrans) et de leur état
  ASSETS.md             Suivi des assets (sprites, tuiles, sons, icônes)
  charte/CHARTE.md      Charte graphique : couleurs, typographies, règles UI
  logos/                Logos (SVG maître + exports PNG)
  icones/               Icône d'application et icônes d'interface
  maquettes/en_cours/   Maquettes en travail
  maquettes/validees/   Maquettes validées (référence pour l'intégration)
  sources/              Fichiers sources lourds (.penpot, .psd, .kra, .aseprite...)
```

## États utilisés dans les suivis

| État | Signification |
|------|---------------|
| 📝 À faire | Pas encore commencé |
| 🎨 Maquette | Maquette en cours dans `maquettes/en_cours/` |
| ✅ Validée | Maquette validée, déplacée dans `maquettes/validees/` |
| 🔧 Intégrée | Implémentée dans le jeu |

## Cycle de vie d'une maquette

1. Créer la maquette dans l'outil (voir ci-dessous), exporter un PNG dans `maquettes/en_cours/<page_id>_v1.png`.
2. Après validation, déplacer le PNG dans `maquettes/validees/<page_id>.png` et passer la ligne de `PAGES.md` à ✅.
3. Intégrer la page dans Godot, puis passer à 🔧. Le test de fumée vérifie que chaque page enregistrée dans `core/autoload/pages.gd` figure dans `PAGES.md`.

## Outils conseillés (gratuits)

| Besoin | Outil | Pourquoi |
|--------|-------|----------|
| Maquettes d'écrans, charte | **Penpot** (penpot.app) | Open source, navigateur, export PNG/SVG, design tokens. Alternative : Figma. |
| Pixel art, sprites animés | **LibreSprite** (gratuit) ou **Aseprite** (payant, référence) | Export de planches de sprites directement utilisables dans Godot. |
| Tuiles isométriques | **Tiled** ou directement le TileMap de Godot | Godot suffit pour peindre les cartes. |
| Logos, icônes vectorielles | **Inkscape** | SVG maître, exports PNG à toutes tailles. |
| Illustrations / peinture | **Krita** | Gratuit, très complet. |
| Sons | **sfxr / jsfxr**, **Audacity** | Bruitages rapides et édition. |

## Fichiers lourds (Git LFS)

Les sources lourdes (`sources/`, `maquettes/`, formats `.psd`, `.kra`, `.aseprite`, `.penpot`, vidéos...) sont suivies par **Git LFS** (voir `.gitattributes`). Installer une fois : `git lfs install`.
