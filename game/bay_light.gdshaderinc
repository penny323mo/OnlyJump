// Optical bearing in the sunset panorama. The parallel shadow and street
// bake use the same azimuth with a higher elevation for the playable route.
const vec3 BAY_SUN = vec3(-.36395,.14570,-.91993);
const vec3 BAY_INLET = vec3(.345,.437,.494);
const vec3 NIGHT_INLET = vec3(.044,.109,.215);

float forward_light(vec3 ray) {
	float x=max(0.,dot(ray,BAY_SUN));
	float x2=x*x;
	float x4=x2*x2;
	return x4*x4;
}

vec3 inlet(vec3 ray) {
	return mix(BAY_INLET,vec3(.91,.675,.436),forward_light(ray));
}
