extends CharacterBody2D

# ============================================================
#  FICHA INDIVIDUAL - Ficha.gd
#
#  Ficha.tscn necesita:
#    Ficha (CharacterBody2D)  <-- este script
#    └── CollisionShape2D     <-- forma: CircleShape2D radio 20
# ============================================================

const VENCE := {0: 2, 1: 0, 2: 1}

var tipo: int = 0
var velocidad: float = 80.0
var direccion: Vector2 = Vector2.ZERO
var main_node: Node
var sprite: Sprite2D
var texturas: Array = []

var tiempo_cambio_dir: float = 0.0
var CAMBIO_INTERVALO: float = 1.5

# ============================================================
func _ready() -> void:
	sprite = Sprite2D.new()
	sprite.centered = true
	add_child(sprite)
	_nueva_direccion()

func init(p_tipo: int, p_velocidad: float, p_main: Node, p_texturas: Array) -> void:
	tipo      = p_tipo
	velocidad = p_velocidad
	main_node = p_main
	texturas  = p_texturas
	_actualizar_visual()

# ============================================================
func _physics_process(delta: float) -> void:
	if main_node == null:
		return

	_buscar_objetivo()

	velocity = direccion * velocidad
	move_and_collide(velocity * delta)

	# Rebotar en bordes
	var vp_size := get_viewport_rect().size
	if position.x < 20:
		position.x = 20
		direccion.x = abs(direccion.x)
	elif position.x > vp_size.x - 20:
		position.x = vp_size.x - 20
		direccion.x = -abs(direccion.x)

	if position.y < 250:
		position.y = 250
		direccion.y = abs(direccion.y)
	elif position.y > vp_size.y - 20:
		position.y = vp_size.y - 20
		direccion.y = -abs(direccion.y)

	# Cambio periódico de dirección
	tiempo_cambio_dir += delta
	if tiempo_cambio_dir >= CAMBIO_INTERVALO:
		tiempo_cambio_dir = 0.0
		_nueva_direccion()

	# Detectar combate por colisión con otras fichas
	for f in main_node.fichas:
		if not is_instance_valid(f) or f == self:
			continue
		if position.distance_to(f.position) < 42.0:
			_resolver_combate(f)

func _nueva_direccion() -> void:
	var angulo := randf() * TAU
	direccion = Vector2(cos(angulo), sin(angulo))
	CAMBIO_INTERVALO = randf_range(1.0, 2.5)

# ---- IA ----
func _buscar_objetivo() -> void:
	var presa_tipo: int = VENCE[tipo]
	var depred_tipo: int = 0
	for k in VENCE:
		if VENCE[k] == tipo:
			depred_tipo = k
			break

	var presa_cercana: Node2D  = _ficha_mas_cercana(presa_tipo)
	var depred_cercano: Node2D = _ficha_mas_cercana(depred_tipo)
	var umbral_huida := 120.0

	if depred_cercano != null and position.distance_to(depred_cercano.position) < umbral_huida:
		var dir_huida := (position - depred_cercano.position).normalized()
		direccion = direccion.lerp(dir_huida, 0.15)
	elif presa_cercana != null:
		var dir_caza := (presa_cercana.position - position).normalized()
		direccion = direccion.lerp(dir_caza, 0.10)

	direccion = direccion.normalized()

func _ficha_mas_cercana(tipo_buscado: int) -> Node2D:
	var mejor: Node2D = null
	var mejor_dist := INF
	for f in main_node.fichas:
		if not is_instance_valid(f) or f == self or f.tipo != tipo_buscado:
			continue
		var d := position.distance_to(f.position)
		if d < mejor_dist:
			mejor_dist = d
			mejor = f
	return mejor

# ---- Combate ----
func _resolver_combate(otra: Node2D) -> void:
	if VENCE[tipo] == otra.tipo:
		otra.tipo = tipo
		otra._actualizar_visual()
		main_node.notificar_conversion(tipo)
	elif VENCE[otra.tipo] == tipo:
		tipo = otra.tipo
		_actualizar_visual()
		main_node.notificar_conversion(tipo)

# ---- Visual ----
func _actualizar_visual() -> void:
	if sprite == null or texturas.size() < 3:
		return
	sprite.texture = texturas[tipo]
	if sprite.texture != null:
		var tex_size := sprite.texture.get_size()
		var escala: float = 40.0 / max(tex_size.x, tex_size.y)
		sprite.scale = Vector2(escala, escala)
