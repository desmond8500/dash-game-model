extends Page
## Mise à jour disponible : notes de version, téléchargement, installation.


func _ready() -> void:
	var u := Updater.available
	%Info.text = "Version %s disponible (installée : %s)." % [u.get("version", "?"), Updater.current_version]
	var notes: String = u.get("notes", "")
	%Notes.text = notes if not notes.is_empty() else "Pas de notes de version."
	%Install.text = "Télécharger l'APK" if OS.has_feature("android") else "Mettre à jour"
	%Progress.visible = false
	%Install.pressed.connect(_on_install)
	%Later.pressed.connect(on_cancel)
	Updater.download_progress.connect(_on_progress)
	Updater.install_failed.connect(_on_failed)
	first_focus = %Install
	super()


func _on_install() -> void:
	%Install.disabled = true
	%Later.disabled = OS.has_feature("windows")
	if OS.has_feature("windows"):
		%Status.text = "Téléchargement…"
		%Progress.visible = true
	else:
		%Status.text = "Le téléchargement s'ouvre dans le navigateur. Installe ensuite l'APK."
	await Updater.install()
	if not OS.has_feature("windows"):
		%Install.disabled = false


func _on_progress(ratio: float) -> void:
	%Progress.value = ratio * 100.0
	if ratio >= 1.0:
		%Status.text = "Installation… le jeu va redémarrer."


func _on_failed(message: String) -> void:
	%Status.text = message
	%Install.disabled = false
	%Later.disabled = false
	%Progress.visible = false


func on_cancel() -> void:
	if not %Later.disabled:
		SceneManager.pop_overlay()
