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
games/
  demo/               Jeu de démonstration (un dossier par jeu dérivé)
design/               Maquettes, icônes, logos, charte graphique (étape 3)
tests/                Test de fumée headless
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

## Tests

```
godot --headless --import
godot --headless res://tests/smoke_test.tscn
```
