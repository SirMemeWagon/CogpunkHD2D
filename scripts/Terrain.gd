extends RefCounted

const RURAL := [7,15,16,17,19,21,27,31]
# Floor selection is independent of the grass scatter used in rural districts.
const BIOMES := {
	2:"solar_sandstone", 7:"mossy_shrine", 15:"mossy_shrine", 16:"mossy_shrine",
	17:"mossy_shrine", 18:"mossy_shrine", 19:"mossy_shrine", 20:"brine_salt",
	21:"solar_sandstone", 27:"brine_salt", 31:"mossy_shrine", 33:"mirror_mesa",
	41:"brine_salt", 42:"mossy_shrine", 43:"glacier_ice", 44:"glacier_ice",
	45:"brine_salt", 46:"mirror_mesa", 47:"mirror_mesa", 50:"mossy_shrine",
	51:"luminary_marble", 52:"mossy_shrine"
}
const EARTH := Color("392822")
var layers: Dictionary = {}

# All top faces use exact integer world coordinates. Indexing welds
# shared corners, including both halves of each road junction.
func quad(color: Color,x: int,z: int,width: int,y: float,weights: Vector4 = Vector4.ZERO) -> void:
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
	var corners := [a,b,c,d]
	for index: int in [0,1,2,0,2,3]:
		surface.set_uv(Vector2(weights[index],0.0))
		surface.add_vertex(corners[index])

# Fade out perpendicular to each connected arm. Both cells sharing an edge
# compute the same weights, including at turns, junctions and dead ends.
func trail(i: int,j: int,links: Array[bool]) -> float:
	var dx := absf(i-2.0)
	var dz := absf(j-2.0)
	var distance := Vector2(dx,dz).length()
	if links[0 if i<2 else 1]:
		distance = minf(distance,dz)
	if links[2 if j<2 else 3]:
		distance = minf(distance,dx)
	return clampf(1.0-distance*0.5,0.0,1.0)

func add_cell(r: Variant,x: int,z: int,kind: String,raised: bool) -> void:
	if kind=="~":
		return
	var left := x*8-4
	var top := z*8-4
	quad(EARTH,left,top,8,-0.05)
	if raised or kind=="B" or r.district==61:
		return
	if not BIOMES.has(r.district):
		quad(r.lane if kind=="=" else r.ground,left,top,8,0.)
		return
	if kind!="=":
		quad(r.ground,left,top,8,0.)
		return
	var links: Array[bool] = []
	for offset: Vector2i in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
		links.append(r.tile(x+offset.x,z+offset.y) in ["=","B"])
	for i: int in 4:
		for j: int in 4:
			var weights := Vector4(trail(i,j,links),trail(i+1,j,links),
				trail(i+1,j+1,links),trail(i,j+1,links))
			quad(r.ground,left+i*2,top+j*2,2,0.,weights)

func finish(r: Variant) -> void:
	var mesh := ArrayMesh.new()
	for color: Color in layers:
		var layer: SurfaceTool = layers[color]
		var base: StandardMaterial3D = r.surface(color)
		var mat: ShaderMaterial = r.floor_material(color) if r.floor_art and color!=EARTH else r.Paint.finish(r,color,base)
		mat.set_shader_parameter("terrain",true)
		if color==r.ground and BIOMES.has(r.district):
			mat.set_shader_parameter("trail_tint",r.lane.lerp(Color.WHITE,0.38))
			mat.set_shader_parameter("snow",r.district==43)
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
