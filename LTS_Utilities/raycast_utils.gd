class_name RayCastUtils
# Static helpers for debugging casts. No need to instance this class:
#     RayCastUtils.debug_raycast($RayCast)
#     RayCastUtils.debug_spherecast($ShapeCast)
#
# `node` arguments are only used to get into the scene tree: the debug markers
# are parented to them, so pass the caster, not something that may be freed.

const HIT_COLOR := Color.RED
const NORMAL_COLOR := Color.GREEN
const PATH_COLOR := Color.YELLOW
const SHAPE_HIT_COLOR := Color(1.0, 0.3, 0.3, 0.35)   # Translucent red: shape stopped here.
const SHAPE_MISS_COLOR := Color(0.6, 0.6, 0.6, 0.25)  # Translucent grey: shape reached the end.

########################################
# Raycast
########################################

# Draws a sphere at the hit point and a line along the surface normal
static func debug_ray_hit(node: Node3D, point: Vector3, normal: Vector3, duration := 1.0, normal_length := 0.5) -> void:
	draw_sphere(node, point, 0.1, HIT_COLOR, duration)
	draw_line(node, point, point + normal * normal_length, NORMAL_COLOR, duration)


static func debug_raycast(ray: RayCast3D, duration := 1.0, normal_length := 0.5) -> void:
	if ray.is_colliding():
		debug_ray_hit(ray, ray.get_collision_point(), ray.get_collision_normal(), duration, normal_length)


########################################
# Sphere cast
########################################

# Draws a ShapeCast3D that uses a SphereShape3D:
# - a yellow line along the cast path (start -> target),
# - a translucent sphere where the shape stopped (red on a hit, grey on a miss),
# - a hit point + normal for every contact.
# Call it after the cast has updated (e.g. after force_shapecast_update()).
static func debug_spherecast(cast: ShapeCast3D, duration := 1.0, normal_length := 0.5) -> void:
	var sphere_shape := cast.shape as SphereShape3D
	if sphere_shape == null:
		push_warning("debug_spherecast: '%s' does not use a SphereShape3D" % cast.name)
		return

	var start := cast.global_position
	var end := cast.to_global(cast.target_position)
	draw_line(cast, start, end, PATH_COLOR, duration)

	if cast.is_colliding():
		# Fraction of the path the sphere can travel before touching something.
		var stop := start.lerp(end, cast.get_closest_collision_safe_fraction())
		draw_sphere(cast, stop, sphere_shape.radius, SHAPE_HIT_COLOR, duration)

		for i in cast.get_collision_count():
			debug_ray_hit(cast, cast.get_collision_point(i), cast.get_collision_normal(i), duration, normal_length)
	else:
		draw_sphere(cast, end, sphere_shape.radius, SHAPE_MISS_COLOR, duration)


########################################
# Drawing primitives
########################################

# Spawns a temporary sphere in world space.
static func draw_sphere(node: Node3D, position: Vector3, radius: float, color: Color, duration := 1.0) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	_spawn(node, mesh, color, duration, Transform3D(Basis.IDENTITY, position))


# Spawns a temporary line in world space.
static func draw_line(node: Node3D, from: Vector3, to: Vector3, color: Color, duration := 1.0) -> void:
	var mesh := ImmediateMesh.new()
	mesh.surface_begin(Mesh.PRIMITIVE_LINES)
	mesh.surface_add_vertex(from)
	mesh.surface_add_vertex(to)
	mesh.surface_end()
	_spawn(node, mesh, color, duration, Transform3D.IDENTITY)


static func _spawn(node: Node3D, mesh: Mesh, color: Color, duration: float, xform: Transform3D) -> void:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = _debug_material(color)
	instance.top_level = true  # Ignore the parent's transform; use world space.
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	node.add_child(instance)
	instance.global_transform = xform
	node.get_tree().create_timer(duration).timeout.connect(instance.queue_free)


static func _debug_material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	mat.no_depth_test = true  # Draw on top of geometry so it's always visible.
	if color.a < 1.0:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return mat
