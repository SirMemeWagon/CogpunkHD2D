extends RefCounted

const RURAL := [7,15,16,17,19,21,27,31]
const EARTH := Color("392822")
var layers: Dictionary = {}

# All top faces use exact integer world coordinates. Indexing welds
# shared corners, including both halves of each road junction.
func quad(color: Color,x: int,z: int,width: int,y: float) -> void:
	if not layers.has(color):
		var layer := SurfaceTool.new()
		layer.begin(Mesh.PRIMITIVE_TRIANGLES)
		layer.set_normal(Vector3.UP)
		layers[color] = layer
	var surface: SurfaceTool = layers[color]
	var a := Vector3(x,y,z)
	var b := a+Vector3.RIGHT*width
	var c := b+Vector3.BACK*width
	var d := a+Vector3.BACK*width
	for vertex: Vector3 in [a,b,c,a,c,d]:
		surface.add_vertex(vertex)

func add_cell(r: Variant,x: int,z: int,kind: String,raised: bool) -> void:
	if kind=="~":
		return
	var left := x*8-4
	var top := z*8-4
	quad(EARTH,left,top,8,-0.05)
	if raised or kind=="B" or r.district==61:
		return
	var rural := RURAL.has(r.district)
	if not rural:
		quad(r.lane if kind=="=" else r.ground,left,top,8,0.)
		return
	for i: int in 4:
		for j: int in 4:
			var dx := -1 if i==0 else 1 if i==3 else 0
			var dz := -1 if j==0 else 1 if j==3 else 0
			var road: bool = kind=="=" and dx*dz==0 and r.tile(x+dx,z+dz) in ["=","B"]
			quad(r.lane if road else r.ground,left+i*2,top+j*2,2,0.)

func finish(r: Variant) -> void:
	var mesh := ArrayMesh.new()
	for color: Color in layers:
		var layer: SurfaceTool = layers[color]
		var base: StandardMaterial3D = r.surface(color)
		var mat: ShaderMaterial = r.floor_material(color) if r.floor_art and color!=EARTH else r.Paint.finish(r,color,base)
		mat.set_shader_parameter("terrain",true)
		# Props can share this color but must retain their sightline cutaway.
		r.screens["terrain_"+str(color)] = mat
		layer.set_material(mat)
		layer.index()
		layer.commit(mesh)
	var surface := MeshInstance3D.new()
	surface.name = "WeldedTerrain"
	surface.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	surface.mesh = mesh
	r.add_child(surface)
