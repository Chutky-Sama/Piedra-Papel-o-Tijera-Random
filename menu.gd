extends Control

# ============================================================
#  MENÚ PRINCIPAL - menu.gd
#
#  Árbol esperado de menu.tscn:
#  Menu (Control)                     ← este script
#  └── VBoxContainer
#      ├── Titulo (Label)
#      ├── LabelCantidad (Label)
#      ├── SliderFichas (HSlider)     min:3 max:100 step:1
#      ├── LabelVelocidad (Label)
#      ├── SliderVelocidad (HSlider)  min:40 max:200 step:10
#      ├── BtnJugar (Button)
#      └── BtnSalir (Button)
# ============================================================

@onready var slider_fichas:    HSlider = $VBoxContainer/SliderFichas
@onready var slider_velocidad: HSlider = $VBoxContainer/SliderVelocidad
@onready var label_cantidad:   Label   = $VBoxContainer/LabelCantidad
@onready var label_velocidad:  Label   = $VBoxContainer/LabelVelocidad
@onready var btn_jugar:        Button  = $VBoxContainer/BtnJugar
@onready var btn_salir:        Button  = $VBoxContainer/BtnSalir

func _ready() -> void:
	slider_fichas.value_changed.connect(_on_slider_fichas)
	slider_velocidad.value_changed.connect(_on_slider_velocidad)
	btn_jugar.pressed.connect(_on_jugar)
	btn_salir.pressed.connect(get_tree().quit)

	_on_slider_fichas(slider_fichas.value)
	_on_slider_velocidad(slider_velocidad.value)
	btn_jugar.grab_focus()

func _on_slider_fichas(val: float) -> void:
	label_cantidad.text = "Cantidad de fichas: %d" % int(val)

func _on_slider_velocidad(val: float) -> void:
	label_velocidad.text = "Velocidad: %d" % int(val)

func _on_jugar() -> void:
	var main_scene := load("res://main.tscn").instantiate()
	main_scene.configurar(int(slider_fichas.value), slider_velocidad.value)
	get_tree().root.add_child(main_scene)
	get_tree().current_scene = main_scene
	queue_free()
