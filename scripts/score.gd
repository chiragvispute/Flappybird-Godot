extends Node2D

@export var digit_textures : Array[Texture2D]
@export var digit_spacing : int = 4

var digits : Array[Sprite2D] = []

func set_score(value: int):
	# Clear old digits
	for d in digits:
		d.queue_free()
	digits.clear()

	var score_str = str(value)

	var total_width := 0
	for c in score_str:
		total_width += digit_textures[int(c)].get_width() + digit_spacing
	total_width -= digit_spacing

	var x_offset := -total_width / 2

	for c in score_str:
		var sprite := Sprite2D.new()
		sprite.texture = digit_textures[int(c)]
		sprite.position = Vector2(x_offset + sprite.texture.get_width() / 2, 0)
		add_child(sprite)
		digits.append(sprite)

		x_offset += sprite.texture.get_width() + digit_spacing
