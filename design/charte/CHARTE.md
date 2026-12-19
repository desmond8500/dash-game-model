# Charte graphique

## Couleurs

| Rôle | Couleur | Utilisation |
|------|---------|-------------|
| Fond | `#121420` | Fond des menus |
| Surface | `#292E42` | Boutons, panneaux |
| Surface survol | `#404A6B` | Bouton survolé / pressé |
| Accent | `#FFCC4D` | Focus clavier/manette, éléments importants |
| Texte | `#F2F2F7` | Texte principal |
| Herbe | `#569448` | Sol de la démo |
| Eau | `#3C6EBE` | Eau de la démo |

Ces valeurs sont appliquées dans `core/ui/theme.tres` : toute modification ici doit y être reportée.

## Typographie

- Titres : Montserrat Bold (à intégrer dans `core/ui/fonts/`)
- Texte : police par défaut de Godot en attendant le choix définitif
- Tailles de référence (viewport 1280x720) : titre 56, sous-titre 40, texte 28, petit 18

## Règles d'interface

- Zones tactiles : **72 px minimum** de hauteur pour les boutons.
- Chaque page définit un `first_focus` : tout doit être utilisable au clavier et à la manette.
- Le focus est indiqué par une bordure de 3 px couleur accent.
- Format de référence 16:9 (1280x720), l'interface s'étend en mode `expand` pour les autres ratios.

## Style des tuiles

- Isométrie 2:1, tuiles 64x32, blocs de hauteur 32 px.
- Pixel art, filtrage `Nearest`, lumière venant du haut-gauche (face gauche plus claire que la face droite).
