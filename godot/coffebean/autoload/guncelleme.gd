extends Node
## Kendiliğinden güncelleme (tasarım belgesi "Kurulum ve kendiliğinden güncelleme (Windows)").
## Açılışta surum.json okunur; yayındaki sürüm daha yeniyse kurulum indirilir, oyun kapanır,
## kurulum sessizce çalışıp oyunu yeni haliyle açar.

const ADRES := "https://github.com/bogacavdar/coffeBean/releases/download/godot-deneme/"
const KONTROL_SURE := 5.0

var katman: CanvasLayer
var yazi: Label
var cubuk: ProgressBar
var indir: HTTPRequest
var hedef := ""
var yeni := ""


func _ready() -> void:
	# yalnız kurulu (dışa aktarılmış) Windows sürümünde
	if not (OS.has_feature("windows") and OS.has_feature("template")):
		return
	hedef = OS.get_user_data_dir().path_join("guncelleme").path_join("CoffeBean_Kurulum.exe")
	DirAccess.make_dir_recursive_absolute(hedef.get_base_dir())
	if FileAccess.file_exists(hedef):
		DirAccess.remove_absolute(hedef)
	var h := HTTPRequest.new()
	h.timeout = KONTROL_SURE
	h.max_redirects = 8
	add_child(h)
	h.request_completed.connect(_surum_geldi.bind(h))
	if h.request(ADRES + "surum.json") != OK:
		h.queue_free()


static func sayi(s: String) -> float:
	return float(s.strip_edges())


func _surum_geldi(sonuc: int, kod: int, _b: PackedStringArray, govde: PackedByteArray, h: HTTPRequest) -> void:
	h.queue_free()
	if sonuc != HTTPRequest.RESULT_SUCCESS or kod != 200:
		return
	var v = JSON.parse_string(govde.get_string_from_utf8())
	if not (v is Dictionary) or not v.has("surum"):
		return
	var bu := String(ProjectSettings.get_setting("application/config/version", "0"))
	yeni = String(v.surum)
	if sayi(yeni) <= sayi(bu):
		return
	# aynı sürüm bir kez kuruldu ama oyun hâlâ eskiyse döngüye girme
	var iz := hedef.get_base_dir().path_join("denendi.txt")
	if FileAccess.file_exists(iz) and FileAccess.get_file_as_string(iz).strip_edges() == yeni:
		return
	_pencere("Yeni sürüm indiriliyor (%s → %s)" % [bu, yeni])
	indir = HTTPRequest.new()
	indir.max_redirects = 8
	indir.download_file = hedef
	indir.download_chunk_size = 262144
	add_child(indir)
	indir.request_completed.connect(_kurulum_geldi)
	if indir.request(ADRES + String(v.get("kurulum", "CoffeBean_Kurulum.exe"))) != OK:
		_basarisiz()


func _process(_d: float) -> void:
	if indir and cubuk:
		var top := indir.get_body_size()
		if top > 0:
			cubuk.value = 100.0 * float(indir.get_downloaded_bytes()) / float(top)


func _kurulum_geldi(sonuc: int, kod: int, _b: PackedStringArray, _g: PackedByteArray) -> void:
	indir.queue_free()
	indir = null
	if sonuc != HTTPRequest.RESULT_SUCCESS or kod != 200 or not FileAccess.file_exists(hedef):
		_basarisiz()
		return
	cubuk.value = 100.0
	yazi.text = "Güncelleme kuruluyor, oyun yeni sürümle açılacak…"
	await get_tree().create_timer(0.6).timeout
	var f := FileAccess.open(hedef.get_base_dir().path_join("denendi.txt"), FileAccess.WRITE)
	if f:
		f.store_string(yeni)
		f.close()
	var pid := OS.create_process(hedef, ["/S", "/BASLAT"])
	if pid <= 0:
		_basarisiz()
		return
	get_tree().quit()


func _basarisiz() -> void:
	if yazi:
		yazi.text = "Güncelleme indirilemedi, şimdilik bu sürümle devam."
	if cubuk:
		cubuk.visible = false
	await get_tree().create_timer(3.0).timeout
	if katman:
		katman.queue_free()
		katman = null


func _pencere(metin: String) -> void:
	katman = CanvasLayer.new()
	katman.layer = 100
	katman.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(katman)
	var perde := ColorRect.new()
	perde.color = Color(0, 0, 0, 0.55)
	perde.set_anchors_preset(Control.PRESET_FULL_RECT)
	perde.mouse_filter = Control.MOUSE_FILTER_STOP
	katman.add_child(perde)
	var kutu := PanelContainer.new()
	kutu.add_theme_stylebox_override("panel", Tema.kutu(Tema.DUGME, 12))
	kutu.custom_minimum_size = Vector2(520, 0)
	var orta := CenterContainer.new()
	orta.set_anchors_preset(Control.PRESET_FULL_RECT)
	perde.add_child(orta)
	orta.add_child(kutu)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	kutu.add_child(v)
	yazi = Tema.yazi(metin, 20, Tema.KAHVE, true)
	yazi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	yazi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(yazi)
	cubuk = ProgressBar.new()
	cubuk.custom_minimum_size = Vector2(0, 26)
	cubuk.max_value = 100.0
	v.add_child(cubuk)
