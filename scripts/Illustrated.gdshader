shader_type spatial;
#include "res://scripts/Sightline.gdshaderinc"
uniform sampler2D base_map : source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D relief : hint_normal,repeat_enable,filter_linear_mipmap;
uniform sampler2D brush : source_color,repeat_enable,filter_linear_mipmap;
uniform vec4 tint : source_color;
uniform float frequency;
uniform float gain;
uniform float strength;
uniform float shine;
uniform float rough;
uniform sampler2D rough_map : repeat_enable,filter_linear_mipmap;
uniform bool mapped;
uniform float lit;
uniform bool roof;
uniform bool leaf;
uniform bool terrain = false;
uniform bool zone_floor = false;
uniform vec4 trail_tint : source_color = vec4(0.0);
uniform bool snow = false;
vec2 mirrored(vec2 coord) {
	vec2 pad = 0.5/vec2(textureSize(base_map,0));
	return clamp(1.0-abs(mod(coord,2.0)-1.0),pad,1.0-pad);
}
varying vec3 world;
varying vec3 axis;
void vertex(){
	vec3 projection_normal=NORMAL;
	if(UV2.x==1. && UV2.y==0.){
		vec3 scale=max(vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz)),vec3(.0001));
		float thickness=min(scale.x,min(scale.y,scale.z));
		float width=min(.21*thickness,clamp(.12*thickness,.04,.18));
		// Masonry.block has one outer coordinate per vertex. Interpolate the
		// adjoining face normals over each bevel, keeping paint projection flat.
		vec3 outer=step(vec3(.48),abs(VERTEX));
		NORMAL=sign(VERTEX)*outer;
		projection_normal=normalize(projection_normal*scale);
		VERTEX=sign(VERTEX)*(.5-(1.0-outer)*width/scale);
	}
	if(leaf){
		vec3 seed = MODEL_MATRIX[3].xyz;
		VERTEX *= 1.0+sin(dot(VERTEX,vec3(13.,9.,7.))+seed.x)*cos(VERTEX.y*17.+seed.z)*0.14;
		VERTEX.x += 0.018*sin(TIME*1.24+seed.z+seed.x*0.5)*(VERTEX.y+0.5);
	}
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	axis=normalize(MODEL_NORMAL_MATRIX*projection_normal);
}
void fragment(){
	if(!terrain && PROJECTION_MATRIX[3][3]==0.0 && aperture(VERTEX)>fract(52.982*fract(dot(floor(FRAGCOORD.xy),vec2(0.06711056,0.00583715))))){discard;}
	vec3 a=abs(axis);
	vec3 u=a.x>a.z?vec3(0,0,1):vec3(1,0,0);
	vec3 v=vec3(0,1,0);
	if(a.y>max(a.x,a.z)){
		u=vec3(1,0,0);
		v=vec3(0,0,-1);
		if(roof){u=vec3(0,0,1); v=vec3(-sign(axis.x+0.0001),0,0);}
	}
	vec2 uv=vec2(dot(u,world),-dot(v,world))*frequency;
	if(snow){
		// Skew the ice grain across the grid and break up mirrored seams.
		uv=mat2(vec2(.8,.6),vec2(-.6,.8))*uv;
		uv+=.045*sin(uv.yx*6.0+uv*2.0);
	}
	// Project the eye onto the same world axes as the painted relief.
	if(!leaf && lit==0.){
		vec3 eye=normalize((INV_VIEW_MATRIX*vec4(VIEW,0.)).xyz);
		float height=dot(texture(base_map,zone_floor?mirrored(uv):uv).rgb,vec3(.299,.587,.114));
		float incidence=abs(dot(axis,eye));
		uv+=vec2(dot(eye,u),-dot(eye,v))*(height-.32)*.025*smoothstep(.08,.36,incidence)/max(.36,incidence);
	}
	vec3 paint=texture(brush,vec2(world.x+world.z*0.37,world.y+world.z*0.81)*0.122).rgb;
	vec3 pigment;
	vec2 bump;
	if(zone_floor){
		// Fold the UV at each join, including the mismatched end grain on the train.
		pigment=texture(base_map,mirrored(uv)).rgb;
		vec2 step_uv=2.0/vec2(textureSize(base_map,0));
		vec3 luma=vec3(.299,.587,.114);
		vec3 dx=texture(base_map,mirrored(uv+vec2(step_uv.x,0.))).rgb;
		vec3 dy=texture(base_map,mirrored(uv+vec2(0.,step_uv.y))).rgb;
		bump=clamp(vec2(dot(pigment-dx,luma),dot(pigment-dy,luma))*1.3,vec2(-.25),vec2(.25));
	}else{
		pigment=texture(base_map,uv).rgb;
		bump=(texture(relief,uv).xy*2.-1.)*strength;
	}
	NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*(u*bump.x+v*bump.y));
	vec3 color=tint.rgb*pigment*gain*(vec3(0.66,0.68,0.76)+paint*0.64);
	if(zone_floor && trail_tint.a>0.0){
		float path=smoothstep(.12,.85,UV.x+(paint.r-.5)*.35);
		if(snow){
			// Powder fills the ice grain away from the compacted blue track.
			vec3 frost=mix(vec3(.58,.77,.96),pigment,.24+.22*path);
			color=frost*(.78+.34*paint)*mix(vec3(1.),vec3(.53,.68,.81),path);
		}else{
			color*=mix(vec3(1.),trail_tint.rgb*1.55,path);
		}
	}
	if(leaf){
		float pattern=texture(brush,vec2(world.x+world.z,world.y-world.z)*0.44).r;
		color *= mix(vec3(0.49,0.7,0.87),vec3(2.45,1.98,1.17),smoothstep(0.36,0.86,pattern+axis.y*0.2));
	}
	ALBEDO=color;
	METALLIC=shine;
	ROUGHNESS=zone_floor?clamp(rough-.26*dot(pigment,vec3(.299,.587,.114)),.36,.93):(mapped?texture(rough_map,uv).r:rough);
	EMISSION=color*shine*0.27+tint.rgb*lit*(0.6+pigment*0.7);
}
