shader_type canvas_item;

uniform float phase : hint_range(0.0, 1.0) = 0.0;
uniform float travel_pixels : hint_range(0.0, 32.0) = 20.0;
uniform float flow_mix : hint_range(0.0, 1.0) = 0.52;
uniform float pixel_step : hint_range(1.0, 8.0, 1.0) = 2.0;
uniform vec2 foam_blue_range = vec2(0.34, 0.7);

void fragment() {
	vec4 still_water = texture(TEXTURE, UV);
	float first_phase = fract(phase);
	float second_phase = fract(phase + 0.5);
	float first_offset = floor(first_phase * travel_pixels / pixel_step) * pixel_step;
	float second_offset = floor(second_phase * travel_pixels / pixel_step) * pixel_step;
	vec3 first_sample = texture(TEXTURE, UV - vec2(0.0, first_offset * TEXTURE_PIXEL_SIZE.y)).rgb;
	vec3 second_sample = texture(TEXTURE, UV - vec2(0.0, second_offset * TEXTURE_PIXEL_SIZE.y)).rgb;
	vec3 flowing_water = mix(first_sample, second_sample, abs(first_phase * 2.0 - 1.0));
	float foam = smoothstep(foam_blue_range.x, foam_blue_range.y, still_water.b);

	COLOR = vec4(mix(still_water.rgb, flowing_water, flow_mix * foam), still_water.a);
}
