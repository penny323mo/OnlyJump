shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

#include "res://game/bay_light.gdshaderinc"
uniform sampler2D palette : source_color, filter_linear, repeat_disable;
uniform sampler2D street_shade : filter_linear_mipmap, repeat_disable;
uniform sampler2D surface_scan : repeat_enable, filter_linear_mipmap;
uniform bool roadway = false;
uniform bool night=false;
uniform bool economy=false;
varying vec3 world;
varying vec3 facade;
varying vec3 wall_normal;
varying float sun;
varying float lot;
varying float height_above_street;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 normal_world = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	wall_normal = normal_world;
	sun = max(dot(normal_world, normalize(vec3(-.72,1.,-1.82))),0.0);
	height_above_street = world.y + 11.9;
	// Stable paint per address, including the side that faces away from camera.
	vec2 block = floor(MODEL_MATRIX[3].xz / 7.0 + 0.5);
	float hue = fract(dot(block,vec2(.38197,.61892)) + block.x*block.y*.071);
	lot=hue;
	facade = hue < .26 ? vec3(.15,.72,.68) : hue < .53 ? vec3(.96,.38,.24) :
	         hue < .78 ? vec3(.98,.74,.41) : vec3(.28,.53,.78);
	if (!night) {
		vec3 lime=mix(vec3(.64,.63,.53),vec3(.99,.861,.682),fract(hue*9.57));
		facade=mix(lime,facade,.23+.34*smoothstep(.4,.62,fract(hue*6.1)));
	}
}

// Project onto the same street plane as scripts/bake-street-shade.gd.
// Compare before averaging so a tower never casts a translucent grey fringe.
float sunshine(vec3 point) {
	float h = point.y+11.9;
	vec2 uv = (point.xz+h*vec2(.72,1.82))/144.+.5;
	if(economy) return 1.-smoothstep(h+.24,h+1.2,48.*textureLod(street_shade,uv,1.).r);
	vec2 d = vec2(.55/1024.,.55/1024.);
	vec4 heights = 48.*vec4(textureLod(street_shade,uv+d,0.).r,
		textureLod(street_shade,uv-d,0.).r,textureLod(street_shade,uv+vec2(d.x,-d.y),0.).r,
		textureLod(street_shade,uv-vec2(d.x,-d.y),0.).r);
	return 1.-dot(smoothstep(vec4(h+.24),vec4(h+.61),heights),vec4(.25));
}

void fragment() {
	vec3 ink = texture(palette,UV).rgb;
	float stripe = floor(UV.x*16.0);
	vec3 paint = ink;
	float lit = night ? 0. : sunshine(world);
	vec3 eye = world-CAMERA_POSITION_WORLD;
	float range = length(eye);
	float towards_sun = max(0.,dot(normalize(eye),BAY_SUN));
	float glint = pow(towards_sun,12.);
	if (roadway) {
		float value = dot(ink,vec3(.24,.58,.18));
		paint = mix(vec3(.09,.15,.23),vec3(.92,.85,.71),value);
		float grit = texture(surface_scan,world.xz/5.).r;
		paint *= .84+.29*grit;
		paint *= mix(vec3(.35,.46,.54),vec3(1.08,.90,.69),lit);
		float film = smoothstep(.37,.69,grit);
		// A cooler strip of reflected sky between the shaded kerbs.
		vec2 lane_dist=abs(mod(world.xz-7.+10.5,21.)-10.5);
		float open_sky=1.-smoothstep(.18,3.42,min(lane_dist.x,lane_dist.y));
		paint*=.78+.22*open_sky;
		paint+=vec3(.035,.085,.12)*open_sky*film*(1.-smoothstep(.08,.42,height_above_street));
		paint += vec3(.94,.48,.20)*lit*film*pow(towards_sun,6.)*.62;
		// The road kit includes thin lamp posts. Their silhouettes are much
		// narrower than road markings and need gentler highlights at distance.
		float post = smoothstep(.4,1.2,height_above_street);
		paint = mix(paint,vec3(.37,.45,.52),.65*post);
		if(night){
			// Broad pools belong to the avenue grid, even on rotated tiles.
			vec2 kerb=lane_dist;
			vec2 lane=kerb.x<kerb.y?world.xz:world.zx;
			vec2 offset=vec2(min(kerb.x,kerb.y)-1.68,mod(lane.y+3.5,7.)-3.5);
			offset.x*=1.32;
			float pool=exp(-.58*dot(offset,offset));
			float sheen=exp(-dot(offset*vec2(1.04,.30),offset*vec2(1.04,.30)));
			paint=paint*vec3(.50,.62,.87)+vec3(1.,.49,.15)*(pool*.61+sheen*film*.46);
		}
		if(economy) {
			vec3 asphalt=night ? vec3(.072,.097,.172) : vec3(.29,.27,.31);
			paint=mix(paint,asphalt,.72*smoothstep(11.,23.,range));
		}
	} else {
		vec3 lights=vec3(0.);
		float value = dot(ink,vec3(.24,.58,.18));
		if (stripe >= 8.0 || (stripe == 3.0 && UV.y < .75)) {
			paint = facade * (.63+.42*value);
		} else if (stripe == 1.0) {
			vec3 mirrored=reflect(normalize(world-CAMERA_POSITION_WORLD),wall_normal);
			float sky=smoothstep(-.55,.04,mirrored.y+.06*sin(mirrored.x*13.));
			paint=mix(vec3(.035,.16,.21),vec3(.37,.75,.82),sky)*(.74+.46*value);
			paint+=vec3(.96,.52,.21)*pow(max(0.,dot(mirrored,BAY_SUN)),14.);
			if(night){
				float floor_id=floor(height_above_street/2.8);
				float block_id=floor(world.x/7.+.5)*.67+floor(world.z/7.+.5)*.43;
				float room=fract(block_id+floor_id*.383);
				lights=mix(vec3(.08,.29,.43),vec3(1.,.61,.25),smoothstep(.42,.72,room));
				lights*=.58+.27*sky;
			}
		} else {
			paint = mix(vec3(.16,.25,.35),vec3(.92,.88,.75),value);
		}
		bool vertical = abs(wall_normal.y)<.4;
		vec2 plane = vertical ? vec2(abs(wall_normal.x)>.5 ? world.z : world.x,world.y) : world.xz;
		vec3 scan = texture(surface_scan,plane*vec2(.27,vertical ? -.27 : .27)).rgb;
		float skin=scan.r;
		bool wall_finish = stripe>=8. || (stripe==3. && UV.y<.75);
		// Glass and sill stone keep their own finishes beside the masonry.
		paint *= 1.+(skin-.53)*(wall_finish ? .54 : .21);
		if (vertical && !night) {
			// Rain streaks and horizontal floor joints belong to the block,
			// so they move with the facade under a sideways camera sweep.
			vec2 st=plane*vec2(.43,.038)+lot;
			float streak=texture(surface_scan,st).r;
			float ledge=abs(fract((height_above_street-.35)/2.75)-.5);
			float mortar=smoothstep(.421,.494,ledge);
			paint*=.88+.22*streak-.16*mortar;
			paint*=1.+lit*.20*(scan.g-scan.b);
		}
		if (vertical && wall_finish) {
			// Deep frames and cool glazing break up the broad, blank end walls.
			vec2 facade_uv=vec2(plane.x/(lot<.49 ? 1.58 : 2.03),(height_above_street-.35)/2.75);
			vec2 pane=abs(fract(facade_uv)-.5);
			vec2 blur=max(fwidth(facade_uv),vec2(.002));
			if(economy) blur=max(blur*1.7,vec2(.061));
			vec2 frame=1.-smoothstep(vec2(.24,.26)-blur,vec2(.24,.26)+blur,pane);
			vec2 glass=1.-smoothstep(vec2(.19,.21)-blur,vec2(.19,.21)+blur,pane);
			float visibility=(1.-smoothstep(.13,.42,max(blur.x,blur.y)))*smoothstep(1.8,2.5,height_above_street);
			vec2 address = floor(facade_uv);
			float room = fract(dot(address,vec2(.366,.574)) + address.x*address.y*.143 + lot);
			vec3 reflection=mix(vec3(.044,.135,.21),vec3(.29,.63,.68),fract(facade_uv.y));
			float blind=1.-smoothstep(.0,.075,abs(fract(facade_uv.y)-.64));
			float mullion=1.-smoothstep(.015,.025+blur.x,pane.x);
			reflection=mix(reflection,vec3(1.,.773,.478),smoothstep(.75,.89,room));
			reflection*=1.-(.51*mullion+.28*blind)*visibility;
			// Recessed lintels and projecting stone sills. Both features
			// follow the same derivative footprint as the pane itself.
			float jamb=clamp(.55+fract(facade_uv.y),.0,1.35);
			paint=mix(paint,paint*.64*jamb,frame.x*frame.y*visibility);
			paint=mix(paint,reflection,glass.x*glass.y*visibility*.96);
			if(economy) lights=vec3(glass.x*glass.y*visibility);
			if(night){
				vec3 lamp=mix(vec3(.09,.57,.78),vec3(1.,.62,.27),step(.52,room));
				vec2 soft=1.-smoothstep(vec2(.19,.21)-1.45*blur,vec2(.19,.21)+1.45*blur,pane);
				lights=lamp*smoothstep(.17,.34,room)*soft.x*soft.y*visibility*(.83+.40*fract(facade_uv.y));
			}
		}
		// Distant sills are often thinner than one phone pixel. Ease their
		// contrast against the neighbourhood palette as they recede.
		float distant = smoothstep(14.,46.,range);
		// Compress contrast *after* lighting. Otherwise a subpixel sill can
		// alternate between a lit top and shaded underside on adjacent frames.
		float bounce = smoothstep(0.0,9.0,height_above_street);
		float roof = smoothstep(.65,.94,wall_normal.y);
		paint = mix(paint, mix(vec3(.15,.23,.28),vec3(.65,.60,.52),skin),roof*.61);
		// Skylight, warm reflected light at the cornice, and direct sun are
		// separate terms. The shaded sides keep their relief after sunset.
		vec3 fill = mix(vec3(.218,.298,.36),vec3(.53,.595,.645),bounce);
		// Roof edges pick up more open sky than the recessed centre.
		vec2 bay_uv=abs(mod(world.xz+3.5,7.)-3.5);
		float rim=smoothstep(1.9,3.25,max(bay_uv.x,bay_uv.y));
		fill += vec3(.14,.19,.18)*roof*(.66+.52*rim);
		vec3 key = vec3(1.01,.692,.387)*lit*sqrt(sun);
		paint *= (fill+key)*(.52+.48*smoothstep(-.68,-.05,wall_normal.y));
		paint += vec3(.265,.173,.097)*lit*roof*(.26+.64*glint+.19*rim);
		paint = mix(paint,facade*.24+vec3(.045,.066,.11),.30*distant);
		// Laundry balconies shade the wall below the projecting rails.
		float bay=floor(world.x/7.+.5)+floor(world.z/7.+.5);
		if(vertical && !economy && mod(bay,3.)==0.){
			vec2 laundry=vec2((plane.x+.31*plane.y)/1.16,plane.y/3.45);
			vec2 blur=max(fwidth(laundry),vec2(.002));
			vec2 folds=abs(fract(laundry)-.5);
			vec2 shade=1.-smoothstep(vec2(.37,.19)-blur,vec2(.37,.19)+blur,folds);
			paint*=1.-.21*shade.x*shade.y*(1.-distant);
		}
		if(night){
			vec3 blue=paint*vec3(.27,.50,.65)+vec3(.009,.024,.038);
			blue+=facade.bgr*vec3(.05,.08,.13)*roof;
			// Fade bright window edges before they become subpixel slivers.
			float falloff=smoothstep(7.,29.,distance(CAMERA_POSITION_WORLD,world));
			// Street shops bounce warm light up into the lowest storeys.
			blue+=vec3(.29,.099,.038)*(1.-bounce)*(.42+.58*skin);
			paint=blue+lights*(1.08-.43*falloff);
		}
		if(economy) {
			// No depth copy in this mode. Keep each building's broad colour
			// and height gradient when its thin ledges slip below one pixel.
			vec3 block=night ? vec3(.034,.060,.15)+facade*.057 :
				facade*vec3(.126,.115,.145)+vec3(.153,.172,.219)+vec3(.16,.093,.082)*bounce;
			float simplify=smoothstep(5.,15.,range);
			paint=mix(paint,block,.21+.67*simplify);
			if(wall_finish) paint+=lights*(night ? vec3(.16) : vec3(-.073,-.048,-.019));
		}
	}
	float air = smoothstep(5.,67.,range);
	vec3 haze = night ? vec3(.096,.165,.295) : mix(vec3(.473,.545,.605),vec3(1.,.769,.544),glint);
	paint=mix(paint,haze,air*.52);
	if (!night) paint+=vec3(.27,.15,.07)*glint*smoothstep(4.,39.,range);
	ALBEDO = paint;
}
