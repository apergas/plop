class_name PointsFlight extends CanvasLayer
## Node, a piece of Game: the sparks a big merge sends to the score, on layer-sparks (over the
## HUD, under the windows). fly() throws count round sparks of text-accent (spark-size) from a
## point of the screen, one every GAP seconds, each flying FLIGHT_TIME along a curve to the score;
## landed(index) says each one arrived (Game shows the points, makes them jump and plays a coin).
## It stops with the pause (its tweens do); clear() drops every spark still flying (a new round).
## Points are in the canvas units the HUD is laid out in (Jar.screen_point(), Hud.score_point()).

signal landed(index: int)

const GAP := 0.05
const FLIGHT_TIME := 0.6
## How far the curve bows out to the side, a fraction of the way.
const BOW := 0.35

var _root: Control


func _init() -> void:
	layer = UiTokens.LAYER_SPARKS
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)


## count sparks from from to to, one every GAP seconds.
func fly(from: Vector2, to: Vector2, count: int) -> void:
	var bend := from.lerp(to, 0.5) + (to - from).orthogonal() * BOW
	for i in count:
		var spark := _spark()
		spark.position = from - spark.size / 2.0
		spark.hide()
		_root.add_child(spark)
		var tween := spark.create_tween()
		tween.tween_interval(GAP * i)
		tween.tween_callback(spark.show)
		tween.tween_method(_place.bind(spark, from, bend, to), 0.0, 1.0, FLIGHT_TIME) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		tween.tween_callback(_land.bind(spark, i))


## Drops every spark still flying (a new round).
func clear() -> void:
	for spark in _root.get_children():
		spark.queue_free()


## A spark at t (0..1) of its curve from, bend, to.
func _place(t: float, spark: Control, from: Vector2, bend: Vector2, to: Vector2) -> void:
	var point := from.lerp(bend, t).lerp(bend.lerp(to, t), t)
	spark.position = point - spark.size / 2.0


func _land(spark: Control, index: int) -> void:
	spark.queue_free()
	landed.emit(index)


func _spark() -> Panel:
	var spark := Panel.new()
	spark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spark.size = Vector2.ONE * UiTokens.SPARK_SIZE
	var style := StyleBoxFlat.new()
	style.bg_color = UiTokens.color(&"text-accent")
	style.set_corner_radius_all(ceili(UiTokens.SPARK_SIZE / 2.0))
	spark.add_theme_stylebox_override(&"panel", style)
	return spark
