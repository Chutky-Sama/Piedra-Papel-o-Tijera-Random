extends Node2D

# ============================================================
#  SIMULACIÓN: PIEDRA PAPEL TIJERA - Main.gd
#  Adjunta este script a un nodo Node2D raíz llamado "Main"
# ============================================================

const FichaScene = preload("res://Ficha.tscn")

@export var cantidad_fichas: int = 20
@export var velocidad_fichas: float = 80.0

# ── Asigna aquí tus 3 texturas desde el Inspector de Main ──
@export var textura_piedra: Texture2D
@export var textura_papel:  Texture2D
@export var textura_tijera: Texture2D

var fichas: Array = []
var contadores := {0: 0, 1: 0, 2: 0}
var simulando: bool = false

var label_info: Label
var label_p: Label
var label_pa: Label
var label_t: Label
var slider: HSlider
var label_slider: Label
var btn_iniciar: Button
var btn_reiniciar: Button

# ============================================================
func _ready() -> void:
	_crear_ui()
	_actualizar_label_slider(cantidad_fichas)

func _crear_ui() -> void:
	var panel := PanelContainer.new()
	panel.position = Vector2(10, 10)
	panel.size = Vector2(260, 220)
	add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	panel.add_child(vbox)

	var titulo := Label.new()
	titulo.text = "🪨 PIEDRA PAPEL TIJERA 🎮"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(titulo)

	label_slider = Label.new()
	vbox.add_child(label_slider)

	slider = HSlider.new()
	slider.min_value = 3
	slider.max_value = 100
	slider.step = 1
	slider.value = cantidad_fichas
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.value_changed.connect(_on_slider_changed)
	vbox.add_child(slider)

	var hbox := HBoxContainer.new()
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(hbox)

	label_p  = _make_counter_label("🪨 0")
	label_pa = _make_counter_label("📄 0")
	label_t  = _make_counter_label("✂️ 0")
	hbox.add_child(label_p)
	hbox.add_child(label_pa)
	hbox.add_child(label_t)

	label_info = Label.new()
	label_info.text = "Ajusta y pulsa INICIAR"
	label_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label_info.autowrap_mode = TextServer.AUTOWRAP_WORD
	vbox.add_child(label_info)

	var hbox2 := HBoxContainer.new()
	hbox2.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(hbox2)

	btn_iniciar = Button.new()
	btn_iniciar.text = "▶ INICIAR"
	btn_iniciar.pressed.connect(_iniciar_simulacion)
	hbox2.add_child(btn_iniciar)

	btn_reiniciar = Button.new()
	btn_reiniciar.text = "🔄 REINICIAR"
	btn_reiniciar.pressed.connect(_reiniciar)
	hbox2.add_child(btn_reiniciar)

func _make_counter_label(txt: String) -> Label:
	var l := Label.new()
	l.text = txt
	l.custom_minimum_size = Vector2(60, 0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l

# ============================================================
func _on_slider_changed(val: float) -> void:
	cantidad_fichas = int(val)
	_actualizar_label_slider(cantidad_fichas)

func _actualizar_label_slider(n: int) -> void:
	label_slider.text = "Cantidad de fichas: %d" % n

# ============================================================
func _iniciar_simulacion() -> void:
	if simulando:
		return

	# Verificar que las texturas estén asignadas
	if textura_piedra == null or textura_papel == null or textura_tijera == null:
		label_info.text = "⚠️ Asigna las 3 texturas en el Inspector de Main"
		return

	_limpiar_fichas()
	simulando = true
	btn_iniciar.disabled = true

	# Array de texturas ordenado por tipo: [piedra, papel, tijera]
	var texturas: Array = [textura_piedra, textura_papel, textura_tijera]

	var viewport_size := get_viewport_rect().size
	var margen := 40.0

	var tipos: Array = []
	for i in range(cantidad_fichas):
		tipos.append(i % 3)
	tipos.shuffle()

	for i in range(cantidad_fichas):
		var ficha: Node2D = FichaScene.instantiate()
		var pos := Vector2(
			randf_range(margen, viewport_size.x - margen),
			randf_range(margen + 240, viewport_size.y - margen)
		)
		ficha.position = pos
		add_child(ficha)
		ficha.init(tipos[i], velocidad_fichas, self, texturas)
		fichas.append(ficha)

	_actualizar_contadores()

func _limpiar_fichas() -> void:
	for f in fichas:
		if is_instance_valid(f):
			f.queue_free()
	fichas.clear()
	simulando = false
	btn_iniciar.disabled = false
	label_info.text = "Ajusta y pulsa INICIAR"

func _reiniciar() -> void:
	_limpiar_fichas()

# ============================================================
func notificar_conversion(tipo_nuevo: int) -> void:
	_actualizar_contadores()
	_revisar_victoria()

func _actualizar_contadores() -> void:
	contadores = {0: 0, 1: 0, 2: 0}
	for f in fichas:
		if is_instance_valid(f):
			contadores[f.tipo] += 1
	label_p.text  = "🪨 %d" % contadores[0]
	label_pa.text = "📄 %d" % contadores[1]
	label_t.text  = "✂️ %d" % contadores[2]

func _revisar_victoria() -> void:
	var vivos := fichas.filter(func(f): return is_instance_valid(f))
	if vivos.size() == 0:
		return
	var tipos_vivos: Array = vivos.map(func(f): return f.tipo)
	var unico: int = tipos_vivos[0]
	for t in tipos_vivos:
		if t != unico:
			return
	var nombres := ["🪨 PIEDRA", "📄 PAPEL", "✂️ TIJERA"]
	label_info.text = "¡Ganó %s!" % nombres[unico]
	simulando = false
	btn_iniciar.disabled = false
