class_name HurtFlash
extends RefCounted

const FLASH_TIME := 0.3


static func play(sprite: SpriteBase3D) -> void:
	sprite.modulate = Color.RED
	sprite.create_tween().tween_property(sprite, "modulate", Color.WHITE, FLASH_TIME)
