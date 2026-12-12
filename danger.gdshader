shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;

uniform bool ring;
uniform float inner_ratio;
uniform float arm_ratio;
uniform float elapsed;

void fragment() {
	vec2 p = abs(UV * 2.0 - 1.0);
	float d = length(p);
	float edge;
	float progress;
	if (ring) {
		edge = min(d - inner_ratio, 1.0 - d);
		progress = (d - inner_ratio) / (1.0 - inner_ratio);
	} else {
		progress = max(p.x, p.y);
		edge = min(arm_ratio - min(p.x, p.y), 1.0 - progress);
	}
	if (edge < 0.0) { discard; }
	bool filled = progress <= elapsed;
	ALBEDO = filled ? vec3(1.0, 0.33, 0.025) : vec3(0.9, 0.015, 0.035);
	ALPHA = filled ? 0.72 : 0.39;
	if (edge < 0.015 || abs(progress - elapsed) < 0.012) {
		ALBEDO = vec3(1.0, 0.84, 0.38);
		ALPHA = 0.96;
	}
}
