extends Node
## Mises à jour automatiques via les Releases GitHub du dépôt
## (réglage de projet dash/update/github_repo).
##  - Windows : télécharge le .zip, remplace l'exécutable et relance le jeu.
##  - Android : ouvre le téléchargement de l'APK (installation par le système).
##  - Autres plateformes : ouvre la page de la release.

signal check_finished(update: Dictionary)  ## {} si aucune mise à jour
signal download_progress(ratio: float)
signal install_failed(message: String)

const API := "https://api.github.com/repos/%s/releases?per_page=15"
const UPDATE_DIR := "user://updates"

var repo: String = ProjectSettings.get_setting("dash/update/github_repo", "")
var current_version: String = ProjectSettings.get_setting("application/config/version", "0.0.0")
## Dernier résultat : {version, tag, notes, url, asset_name, asset_url, size}
var available: Dictionary = {}
var checking := false
var _checked_this_session := false
var _http: HTTPRequest


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_http = HTTPRequest.new()
	_http.use_threads = true
	_http.timeout = 20.0
	add_child(_http)
	_cleanup_previous_install()


## Vrai si la vérification a un sens (jeu exporté, dépôt configuré).
func is_supported() -> bool:
	return not repo.is_empty() and not OS.has_feature("editor")


## Vérification automatique (une fois par session, si activée dans les options).
func auto_check() -> void:
	if _checked_this_session or not Settings.auto_update or not is_supported():
		return
	_checked_this_session = true
	check()


func check() -> void:
	if checking or repo.is_empty():
		return
	checking = true
	var headers := PackedStringArray(["Accept: application/vnd.github+json", "User-Agent: DashGameModel-Updater"])
	var err := _http.request(API % repo, headers)
	if err != OK:
		checking = false
		check_finished.emit({})
		return
	var res: Array = await _http.request_completed
	checking = false
	available = {}
	if res[0] == HTTPRequest.RESULT_SUCCESS and res[1] == 200:
		var data: Variant = JSON.parse_string((res[3] as PackedByteArray).get_string_from_utf8())
		if data is Array:
			available = pick_update(data, current_version, Settings.update_prereleases, platform_suffix())
	check_finished.emit(available)


# --- Logique pure (testée) -------------------------------------------------

## Suffixe de fichier attendu pour la plateforme courante.
static func platform_suffix() -> String:
	if OS.has_feature("windows"):
		return "-windows.zip"
	if OS.has_feature("android"):
		return "-android.apk"
	return ""


## Convertit "0.4.0-build.7" en [0, 4, 0, 7] ; une version stable "0.4.0"
## devient [0, 4, 0, 1000000] (plus récente que tous ses builds de test).
static func parse_version(v: String) -> Array:
	v = v.trim_prefix("v")
	var main := v.get_slice("-", 0)
	var parts := []
	for p in main.split("."):
		parts.append(int(p))
	while parts.size() < 3:
		parts.append(0)
	var build := 1000000
	var m := RegEx.create_from_string("build\\.(\\d+)").search(v)
	if m:
		build = int(m.get_string(1))
	parts.append(build)
	return parts


static func is_newer(candidate: String, current: String) -> bool:
	var a := parse_version(candidate)
	var b := parse_version(current)
	for i in a.size():
		if a[i] != b[i]:
			return a[i] > b[i]
	return false


## Choisit la release la plus récente, plus récente que current et
## disposant d'un fichier pour la plateforme (suffix vide = page web).
static func pick_update(releases: Array, current: String, allow_pre: bool, suffix: String) -> Dictionary:
	var best := {}
	for r in releases:
		if r.get("draft", false) or (r.get("prerelease", false) and not allow_pre):
			continue
		var version := String(r.get("tag_name", "")).trim_prefix("v")
		if not is_newer(version, current):
			continue
		if not best.is_empty() and not is_newer(version, best.version):
			continue
		var info := {
			"version": version,
			"tag": r.get("tag_name", ""),
			"notes": r.get("body", ""),
			"url": r.get("html_url", ""),
			"asset_name": "",
			"asset_url": "",
			"size": 0,
		}
		if not suffix.is_empty():
			for a in r.get("assets", []):
				if String(a.get("name", "")).ends_with(suffix):
					info.asset_name = a.name
					info.asset_url = a.get("browser_download_url", "")
					info.size = int(a.get("size", 0))
			if info.asset_url.is_empty():
				continue
		best = info
	return best


# --- Installation ------------------------------------------------------------

## Lance l'installation de la mise à jour disponible.
func install() -> void:
	if available.is_empty():
		return
	if OS.has_feature("windows") and not available.asset_url.is_empty():
		await _install_windows()
	elif not available.get("asset_url", "").is_empty():
		# Android : le navigateur télécharge l'APK, le système propose l'installation.
		OS.shell_open(available.asset_url)
	else:
		OS.shell_open(available.url)


func _install_windows() -> void:
	DirAccess.make_dir_recursive_absolute(UPDATE_DIR)
	var zip_path := UPDATE_DIR.path_join(available.asset_name)
	_http.download_file = zip_path
	var err := _http.request(available.asset_url, PackedStringArray(["User-Agent: DashGameModel-Updater"]))
	if err != OK:
		_http.download_file = ""
		install_failed.emit("Téléchargement impossible (%s)." % error_string(err))
		return
	var done := false
	_http.request_completed.connect(func(_a, _b, _c, _d): done = true, CONNECT_ONE_SHOT)
	while not done:
		var total := _http.get_body_size()
		if total > 0:
			download_progress.emit(float(_http.get_downloaded_bytes()) / total)
		await get_tree().create_timer(0.2, true).timeout
	_http.download_file = ""
	download_progress.emit(1.0)
	var exe := OS.get_executable_path()
	var zip := ZIPReader.new()
	if zip.open(ProjectSettings.globalize_path(zip_path)) != OK:
		install_failed.emit("Archive de mise à jour illisible.")
		return
	var exe_name := ""
	for f in zip.get_files():
		if f.get_extension().to_lower() == "exe":
			exe_name = f
	if exe_name.is_empty():
		install_failed.emit("Aucun exécutable dans la mise à jour.")
		return
	var bytes := zip.read_file(exe_name)
	zip.close()
	# Windows autorise à renommer un exécutable en cours d'utilisation.
	var old := exe + ".old"
	if FileAccess.file_exists(old):
		DirAccess.remove_absolute(old)
	if DirAccess.rename_absolute(exe, old) != OK:
		install_failed.emit("Impossible de remplacer le jeu (dossier protégé ?). Télécharge la mise à jour manuellement.")
		OS.shell_open(available.url)
		return
	var f := FileAccess.open(exe, FileAccess.WRITE)
	if f == null:
		DirAccess.rename_absolute(old, exe)
		install_failed.emit("Écriture de la mise à jour impossible.")
		return
	f.store_buffer(bytes)
	f.close()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(zip_path))
	OS.create_process(exe, [])
	get_tree().quit()


func _cleanup_previous_install() -> void:
	if OS.has_feature("windows") and not OS.has_feature("editor"):
		var old := OS.get_executable_path() + ".old"
		if FileAccess.file_exists(old):
			DirAccess.remove_absolute(old)
