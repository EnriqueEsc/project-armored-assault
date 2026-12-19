shader_type spatial;

uniform bool use_deformation = true;
uniform sampler2D buffer : filter_nearest, repeat_disable;

uniform sampler2D texture_1 : source_color, repeat_enable;
uniform sampler2D texture_2 : source_color, repeat_enable;
uniform sampler2D texture_3 : source_color, repeat_enable;

uniform sampler2D splat_map : filter_linear, repeat_disable;

uniform int buffer_width = 1024;

uniform vec2 mask_uv_min = vec2(0.0);
uniform vec2 mask_uv_size = vec2(1.0);

uniform float uv_scale = 1.0;
uniform float anti_tile_blend : hint_range(0.0, 0.5) = 0.35;

uniform bool enable_random_rotation = true;
uniform bool enable_random_offset = true;
uniform float random_seed = 1.0;

varying float deformation;
varying vec2 splat_uv;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21) + random_seed);
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

vec2 randomize_tile_uv(vec2 uv) {
	vec2 cell = floor(uv);
	vec2 local_uv = fract(uv);
	float rnd = hash21(cell);
	
	if (enable_random_rotation) {
		int rot = int(floor(rnd * 4.0));
		if (rot == 1) {
			local_uv = vec2(local_uv.y, 1.0 - local_uv.x);
		} else if (rot == 2) {
			local_uv = vec2(1.0 - local_uv.x, 1.0 - local_uv.y);
		} else if (rot == 3) {
			local_uv = vec2(1.0 - local_uv.y, local_uv.x);
		}
	}
	
	if (enable_random_offset) {
		float ox = hash21(cell + vec2(17.1, 31.7));
		float oy = hash21(cell + vec2(53.3, 11.9));
		local_uv = fract(local_uv + vec2(ox, oy));
	}
	return local_uv;
}

vec3 sample_no_tile(sampler2D tex, vec2 uv) {
	vec2 uv_a = (enable_random_rotation || enable_random_offset) ? randomize_tile_uv(uv) : uv;
	vec3 col_a = texture(tex, uv_a).rgb;
	vec3 col_b = texture(tex, uv * 0.23 + vec2(0.37, 0.71)).rgb;
	
	return mix(col_a, col_b, anti_tile_blend);
}

void vertex() {
	splat_uv = (UV - mask_uv_min) / mask_uv_size;
	deformation = 0.0;
	
	if (use_deformation) {
		int global_index = int(UV2.x);
		int x = global_index % buffer_width;
		int y = global_index / buffer_width;
		ivec2 pixel_coord = ivec2(x, y);
		vec3 new_pos = texelFetch(buffer, pixel_coord, 0).rgb;
		
		deformation = distance(VERTEX, new_pos);
		VERTEX = new_pos;
	}
}

void fragment() {
	vec3 weights = texture(splat_map, splat_uv).rgb;
	float total = weights.r + weights.g + weights.b;
	
	if (total < 0.001)
		weights = vec3(1.0, 0.0, 0.0);
	else 
		weights /= total;
	
	vec2 scaled_uv = UV * uv_scale;
	vec3 txt1 = sample_no_tile(texture_1, scaled_uv);
	vec3 txt2 = sample_no_tile(texture_2, scaled_uv);
	vec3 txt3 = sample_no_tile(texture_3, scaled_uv);
	vec3 base = txt1 * weights.r + txt2 * weights.g + txt3 * weights.b;
	
	if (deformation > 0.1)
		base = mix(base, vec3(0.2, 0.1, 0.0), clamp(deformation, 0.0, 1.0));
	ALBEDO = base;
}
