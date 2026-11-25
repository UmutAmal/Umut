extends RefCounted
class_name BiboArt
## Builds a rubbery little creature (rounded body + big eyes) under a host node.
## Used for the player, NPCs and bosses so everything reads as a "Bibo", not a capsule.
## Returns the body MeshInstance3D so callers can flash/squash it.

static func decorate(host: Node3D, color: Color, r: float) -> MeshInstance3D:
	var body := MeshInstance3D.new()
	body.name = "BiboBody"
	var sphere := SphereMesh.new()
	sphere.radius = r
	sphere.height = r * 2.1
	body.mesh = sphere
	body.set_surface_override_material(0, _mat(color, 0.5, 0.06))
	host.add_child(body)

	for sx in [-1.0, 1.0]:
		var eye := MeshInstance3D.new()
		var es := SphereMesh.new()
		es.radius = r * 0.3
		es.height = r * 0.6
		eye.mesh = es
		eye.position = Vector3(sx * r * 0.38, r * 0.4, -r * 0.72)
		eye.set_surface_override_material(0, _mat(Color("#F5F7FC"), 0.25, 0.0))
		body.add_child(eye)

		var pupil := MeshInstance3D.new()
		var ps := SphereMesh.new()
		ps.radius = r * 0.14
		ps.height = r * 0.28
		pupil.mesh = ps
		pupil.position = Vector3(sx * r * 0.4, r * 0.4, -r * 0.9)
		pupil.set_surface_override_material(0, _mat(Color("#10141F"), 0.2, 0.0))
		body.add_child(pupil)

		var foot := MeshInstance3D.new()
		var fs := SphereMesh.new()
		fs.radius = r * 0.28
		fs.height = r * 0.34
		foot.mesh = fs
		foot.position = Vector3(sx * r * 0.42, -r * 0.95, r * 0.1)
		foot.set_surface_override_material(0, _mat(color.darkened(0.35), 0.5, 0.0))
		body.add_child(foot)

	var mouth := MeshInstance3D.new()
	var mm := BoxMesh.new()
	mm.size = Vector3(r * 0.4, r * 0.09, r * 0.06)
	mouth.mesh = mm
	mouth.position = Vector3(0.0, r * 0.05, -r * 0.98)
	mouth.set_surface_override_material(0, _mat(Color("#10141F"), 0.3, 0.0))
	body.add_child(mouth)

	return body

static func _mat(c: Color, rough: float, emis: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = 0.0
	if emis > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = emis
	return m
