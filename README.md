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
    audio.gd          Musique (fondu enchaîné), effets, sons d'interface automatiques
    game_state.gd     Drapeaux de la partie (quêtes, dialogues) et conditions
    dialogues.gd      Chargement et lancement des dialogues JSON
    saves.gd          Sauvegardes (3 emplacements JSON dans user://saves/)
    updater.gd        Mises à jour automatiques depuis les Releases GitHub
  game/
    game_world.gd     Page de jeu générique : cartes, joueur, passages, sauvegarde
  audio/              Sons d'interface communs
  pages/              Pages communes : démarrage, menu, options, pause, dialogue, sac, sauvegarde
  ui/                 Thème, classe de base Page, joystick virtuel, commandes tactiles
  actors/             Joueur, PNJ (Npc), Interactable, coffre, passage (Warp), CharacterSheet
games/
  demo/               Jeu de démonstration (un dossier par jeu dérivé)
    setup.gd          Configuration du jeu : pages et sons enregistrés au démarrage
    art/              Tuiles, planche du héros (8 directions), objets
    audio/            Musiques et bruitages du jeu
    dialogues/        Dialogues du jeu (un fichier JSON par PNJ ou scène)
    maps/             Cartes isométriques : island (île), cave (grotte)
    items.json        Catalogue des objets (nom, description, icône, quantité max)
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
| Sac        | I / Tab                    | Y                | Bouton « Sac »             |
| Pause      | Échap / P                  | Start            | Bouton « II »              |

Le périphérique actif est détecté automatiquement (`InputManager.device_changed`) : le joystick virtuel n'apparaît qu'en mode tactile, et le focus clavier/manette est placé automatiquement sur les menus.

## Ajouter une page

1. Créer une scène dont la racine utilise un script `extends Page` (renseigner `first_focus`).
2. L'enregistrer : `Pages.register(&"inventaire", "res://games/mon_jeu/inventaire.tscn")`.
3. L'ouvrir : `SceneManager.goto(&"inventaire")` ou `SceneManager.push_overlay(&"inventaire")`.

## Créer un nouveau RPG

Copier `games/demo/` vers `games/<nom_du_jeu>/`, adapter son `setup.gd` (pages, sons), puis faire pointer `GAME_SETUP` dans `core/main.gd` vers ce fichier.

## Animations du personnage

La planche du héros (`games/demo/art/hero_sheet.png`) contient **8 lignes**, une par direction dans l'ordre `s, se, e, ne, n, nw, w, sw`, et des colonnes d'images de 32x48 : d'abord le repos (2 images) puis la marche (4 images). Pour un autre personnage, il suffit de fournir une planche au même format et de régler `sheet`, `frame_size`, `idle_frames` et `walk_frames` dans l'inspecteur du `Player`. Le signal `stepped` sert à jouer le bruit de pas.

## Cartes et passages

- Enregistrer les cartes dans `setup.gd` : `GameWorld.register_map(&"island", "res://...", true)` (la dernière valeur = carte de départ).
- Dans une carte : un nœud `Spawns` contient des `Marker2D` (points d'arrivée, `start` par défaut), et des `Warp` (`core/actors/warp.tscn`) avec `target_map` et `target_spawn`.
- Métadonnées de la racine de carte : `music` (clé de musique) et `display_name` (affiché dans les sauvegardes).
- Plan texte du générateur : chiffres = passages, lettres minuscules = points d'arrivée (voir `tools/build_demo_map.gd`).

## Objets et inventaire

- Catalogue : `games/<jeu>/items.json` (`name`, `description`, `icon`, `stack`).
- Code : `GameState.add_item(&"potion", 2)`, `remove_item`, `item_count`.
- Coffres : propriétés `item_id` et `item_count` ; l'ouverture est mémorisée (et sauvegardée).
- Dialogues : `"give": {"coin": 10}`, `"take": {"key": 1}` et conditions `has:gem`, `has:coin >= 10`.

## Sauvegarde

- 3 emplacements dans `user://saves/slot_<n>.json` : carte, position, orientation, drapeaux, inventaire, temps de jeu.
- Menu principal : **Continuer** (dernière sauvegarde), **Nouvelle partie**, **Charger**. Pause : **Sauvegarder**.
- Code : `Saves.save(1)`, `Saves.load_slot(1)`, `Saves.latest_slot()`.

## Dialogues

Un dialogue est un fichier JSON dans `games/<jeu>/dialogues/<id>.json` (exemple complet : `sage.json`) :

```json
{
  "entry": [ { "if": "met_sage", "node": "again" }, { "node": "intro" } ],
  "nodes": {
    "intro": { "speaker": "Sage", "text": "Bonjour !", "set": { "met_sage": true }, "next": "menu" },
    "menu":  { "speaker": "Sage", "text": "Que veux-tu ?", "choices": [
                 { "text": "Une quête ?", "next": "quest", "if": "!quest_done" },
                 { "text": "Au revoir.", "next": "bye" } ] }
  }
}
```

- `entry` : premier nœud dont la condition `if` est vraie (sinon `start`).
- `set` : drapeaux posés dans `GameState` (sur un nœud ou un choix).
- `if` : conditions du type `flag`, `!flag`, `flag >= 3`, combinables avec `and`.
- `{flag}` dans un texte est remplacé par la valeur du drapeau ; le BBCode (`[b]`, `[color=#ffcc4d]`) est accepté.
- Pas de `next` ni de choix : le dialogue se ferme.

Pour un PNJ : instancier une scène avec `core/actors/npc.gd` (voir `games/demo/sage.tscn`) et renseigner `dialogue_id`. Depuis le code : `await Dialogues.start(&"id")`.

Commandes : E / Espace / A ou toucher l'écran pour avancer (un premier appui affiche tout le texte), choix au clavier, à la manette ou au doigt.

## Son

- Bus audio : `Music` et `SFX` (réglables dans Options).
- `Audio.register(&"cle", "res://...")` puis `Audio.play_sfx(&"cle")` ou `Audio.play_music(&"cle")`.
- Tous les boutons jouent automatiquement un son au focus (clavier/manette) et au clic. Pour l'éviter sur un bouton : `set_meta(&"no_ui_sound", true)`.

## Carte isométrique

- Tuiles 64x32 (losange 2:1), TileSet `TILE_LAYOUT_DIAMOND_DOWN`.
- Deux calques : `Ground` (sol) et `World/Walls` (murs, triés en profondeur avec le joueur et les objets via `y_sort_enabled`).
- Collisions : murs et eau bloquent le joueur (calque physique 1).
- Les cartes de démo sont produites depuis un plan texte (`tools/build_demo_map.gd`) puis s'édite librement dans l'éditeur :
  `godot --headless res://tools/build_demo_map.tscn`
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

**Signature Android** : les secrets sont configurés sur ce dépôt (clé stable). Sans secret, l'APK est signé avec une clé temporaire (une nouvelle installation doit désinstaller l'ancienne). Pour une clé stable, ajouter dans *Settings > Secrets and variables > Actions* : `ANDROID_KEYSTORE_BASE64` (keystore encodé en base64), `ANDROID_KEYSTORE_ALIAS`, `ANDROID_KEYSTORE_PASSWORD`. Si l'un d'eux est faux, le build publie quand même la version Windows et affiche « Clé Android invalide » dans les logs : ressaisir les secrets sans espace ni retour à la ligne.

## Mises à jour automatiques

Le jeu interroge les Releases GitHub du dépôt indiqué dans le réglage de projet `dash/update/github_repo` (dépôt public requis).

- Au premier affichage du menu principal (si l'option est active), un bouton **« Mise à jour X disponible »** apparaît quand une version plus récente existe.
- **Windows** : « Mettre à jour » télécharge le `.zip`, remplace l'exécutable et relance le jeu (le jeu doit être dans un dossier modifiable, pas dans `Program Files`).
- **Android** : « Télécharger l'APK » ouvre le téléchargement ; le système propose ensuite l'installation par-dessus (même clé de signature).
- **Options** : activer/désactiver la vérification automatique, inclure ou non les builds de test (`-build.N`), bouton « Rechercher les mises à jour ».
- Ordre des versions : `0.4.0-build.7` < `0.4.0-build.8` < `0.4.0` (stable) < `0.5.0-build.1`.
