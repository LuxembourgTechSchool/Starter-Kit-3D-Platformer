extends Node3D

@onready var ray: RayCast3D = $RayCast3D

func _ready() -> void:
	ray.enabled = false

func _on_timer_timeout() -> void:
	print('[0_RayCast] Tick')
	ray.force_raycast_update()
	if ray.is_colliding():
		var enemy := ray.get_collider() as Enemy
		if enemy:
			print('[0_RayCast] Found : ' + enemy.name)
			enemy.hit()
			RayCastUtils.debug_ray_hit(self, ray.get_collision_point(), ray.get_collision_normal(), 0.5)
