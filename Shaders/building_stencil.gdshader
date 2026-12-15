shader_type spatial;
render_mode unshaded, cull_front, depth_draw_never;
stencil_mode read, compare_not_equal, 1;

uniform vec4 outline_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float outline_thickness : hint_range(0.0, 0.2) = 0.02;
uniform float cutout_radius : hint_range(0.0, 10.0) = 2.0;
uniform float cutout_feather : hint_range(0.0, 5.0) = 1.0;
global uniform vec3 player_pos;
varying vec3 world_position;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX += NORMAL * outline_thickness;
}

void fragment() {
	vec3 player_view_pos = (VIEW_MATRIX * vec4(player_pos, 1.0)).xyz;
	float distance_to_player_screen = distance(VERTEX.xy, player_view_pos.xy);
	float circle_mask = smoothstep(cutout_radius, cutout_radius + cutout_feather, distance_to_player_screen);
	float frag_dist_xz = distance(CAMERA_POSITION_WORLD.xz, world_position.xz);
	float player_dist_xz = distance(CAMERA_POSITION_WORLD.xz, player_pos.xz);
	float is_behind = smoothstep(player_dist_xz - 0.5, player_dist_xz, frag_dist_xz);
	
	float final_mask = mix(circle_mask, 1.0, is_behind);
	float is_ortho = PROJECTION_MATRIX[3][3];
	final_mask = mix(final_mask, 1.0, is_ortho);
	
	if (final_mask < 0.5) {
		discard;
	}
	ALBEDO = outline_color.rgb;
}
