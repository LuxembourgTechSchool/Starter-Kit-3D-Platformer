extends Node3D

@onready var ray: ShapeCast3D = $ShapeCast3D

func _ready() -> void:
	ray.enabled = false

func _on_timer_timeout() -> void:
	print('[1_ShapeCast] Tick')
	ray.force_shapecast_update()
	RayCastUtils.debug_spherecast(ray, 0.5)
	if ray.is_colliding():
		print("[1_ShapeCast] hit %d object(s):" % ray.get_collision_count())
		for i in ray.get_collision_count():
			var collider := ray.get_collider(i) as Node
			print("  - '%s' at %s" % [ collider.name if collider else "?", ray.get_collision_point(i), ])
			
			if collider is Enemy:
				print('[1_ShapeCast] Found Enemy')
				var enemy := collider as Enemy
				enemy.hit()
