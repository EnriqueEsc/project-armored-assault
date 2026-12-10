shader_type canvas_item;
render_mode unshaded;

uniform vec4 color : source_color = vec4(1.0, 0.45, 0.08, 1.0);

//0 = Square
//1 = Circle
uniform int shape = 1;

//0 = Opaque
//1 = Additive
//2 = Alpha
uniform int blend_mode = 1;

uniform float intensity : hint_range(0.0, 5.0) = 1.0;
uniform float softness : hint_range(0.1, 8.0) = 2.5;
uniform vec2 shape_scale = vec2(1.0);
uniform float edge_width : hint_range(0.0, 1.0) = 1.0;
uniform bool inverted = false;
uniform float alpha_multiplier : hint_range(0.0, 1.0) = 1.0;

void fragment()
{
	vec2 p = (UV - vec2(0.5)) * 2.0;
	p /= max(shape_scale, vec2(0.001));
	float dist = 0.0;
	
	if (shape == 1)
		dist = length(p);
	else
		dist = max(abs(p.x), abs(p.y));
		
	float mask = pow(1.0 - clamp(dist, 0.0, 1.0), softness);
	float edge = smoothstep(1.0 - edge_width, 1.0, dist);
	
	if (edge_width < 0.001)
		edge = 1.0;
		
	float final_mask = inverted ? edge : mask;
	COLOR = color;
	
	if (blend_mode == 1)
	{
		COLOR.rgb *= intensity;
		COLOR.a *= final_mask * alpha_multiplier;
	}
	else if (blend_mode == 2)
	{
		COLOR.a *= final_mask * alpha_multiplier;
	}
	else
	{
		COLOR.a *= final_mask;
	}
}
