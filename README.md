# Dash Game Model

Template de **RPG isométrique** pour Windows et mobile (Android, iOS), jouable au **tactile**, au **clavier** et à la **manette**. Il sert de base commune à plusieurs jeux.

- Moteur : [Godot 4.6](https://godotengine.org/) (rendu *Compatibility* pour la meilleure compatibilité mobile)
- Version : voir `VERSION` et `application/config/version` dans `project.godot`

## Structure

```
core/                 Socle commun à tous les jeux
  autoload/           Singletons globaux
    pages.gd          Registre des pages (id -> scène)
    scene_manager.gd  Navigation, fondus, overlays (pause, options), historique
    input_manager.gd  Entrées unifiées clavier / manette / tactile
    settings.gd       Options sauvegardées (user://settings.cfg)
  pages/              Pages communes : menu principal, options, pause
  ui/                 Thème, classe de base Page, joystick virtuel, commandes tactiles
  actors/             Joueur isométrique, objets interactifs (Interactable), coffre
games/
  demo/               Jeu de démonstration (un dossier par jeu dérivé)
    art/              Tuiles et sprites provisoires
    demo_map.tscn     Carte isométrique (générée puis éditable dans Godot)
design/               Maquettes, icônes, logos, charte graphique, suivi des pages et assets (voir design/README.md)
tests/                Test de fumée headless
tools/                Générateur de carte, captures d'écran automatiques
```

## Contrôles

| Action     | Clavier                    | Manette          | Tactile                    |
|------------|----------------------------|------------------|----------------------------|
| Déplacement| ZQSD / WASD / flèches      | Stick gauche, croix | Joystick virtuel (moitié gauche) |
| Interagir  | E / Espace / Entrée        | A                | Bouton « A »               |
| Retour     | Retour arrière             | B                | -                          |
| Pause      | Échap / P                  | Start            | Bouton « II »              |

Le périphérique actif est détecté automatiquement (`InputManager.device_changed`) : le joystick virtuel n'apparaît qu'en mode tactile, et le focus clavier/manette est placé automatiquement sur les menus.

## Ajouter une page

1. Créer une scène dont la racine utilise un script `extends Page` (renseigner `first_focus`).
2. L'enregistrer : `Pages.register(&"inventaire", "res://games/mon_jeu/inventaire.tscn")`.
3. L'ouvrir : `SceneManager.goto(&"inventaire")` ou `SceneManager.push_overlay(&"inventaire")`.

## Créer un nouveau RPG

Copier `games/demo/` vers `games/<nom_du_jeu>/`, puis faire pointer `Pages.GAME` vers sa scène (via `Pages.register(Pages.GAME, ...)`).

## Carte isométrique

- Tuiles 64x32 (losange 2:1), TileSet `TILE_LAYOUT_DIAMOND_DOWN`.
- Deux calques : `Ground` (sol) et `World/Walls` (murs, triés en profondeur avec le joueur et les objets via `y_sort_enabled`).
- Collisions : murs et eau bloquent le joueur (calque physique 1).
- La carte de démo est produite depuis un plan texte (`tools/build_demo_map.gd`) puis s'édite librement dans l'éditeur :
  `godot --headless -s res://tools/build_demo_map.gd`
- `Player.iso_vertical_factor` (0.5 par défaut) aligne les diagonales sur les bords des tuiles.

## Tests

```
godot --headless --import
godot --headless res://tests/smoke_test.tscn
# Captures d'écran (nécessite un affichage, ou xvfb-run sous Linux)
godot res://tools/screenshot.tscn -- /chemin/sortie
```

## Builds versionnés

Le workflow `.github/workflows/build.yml` tourne à chaque push sur `main` :

1. lit la version dans `VERSION` (ex. `0.1.0`) et ajoute le numéro de build : `0.1.0-build.12` ;
2. lance le test de fumée ;
3. exporte Windows (`.zip` contenant le `.exe`) et Android (`.apk`, arm64 + armv7) ;
4. publie une pré-release GitHub `v0.1.0-build.12` avec les fichiers.

Pour une version stable : mettre à jour `VERSION`, pousser, puis créer et pousser le tag `v<VERSION>`.

**Signature Android** : sans secret, l'APK est signé avec une clé temporaire (une nouvelle installation doit désinstaller l'ancienne). Pour une clé stable, ajouter dans *Settings > Secrets and variables > Actions* : `ANDROID_KEYSTORE_BASE64` (keystore encodé en base64), `ANDROID_KEYSTORE_ALIAS`, `ANDROID_KEYSTORE_PASSWORD`.
