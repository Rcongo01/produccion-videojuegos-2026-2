// res://src/shaders/monitor.gdshader
// Lab 13: aspecto de monitor de cámara sobre la vista (capa de interfaz). Viñeta en los bordes,
// líneas horizontales que bajan con TIME y "estática" al cambiar de cámara (static_amount, que
// GDScript anima de 1 a 0 con un Tween). No usa textura: todo sale de las coordenadas UV.
shader_type canvas_item;

uniform vec4 tint : source_color = vec4(0.05, 0.12, 0.1, 1.0);
uniform float vignette : hint_range(0.0, 1.0) = 0.55;
uniform float line_count : hint_range(50.0, 400.0) = 180.0;
uniform float line_strength : hint_range(0.0, 0.3) = 0.06;
uniform float static_amount : hint_range(0.0, 1.0) = 0.0;

float noise(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 c = UV - vec2(0.5);
	float vig = smoothstep(0.35, 0.75, length(c * vec2(1.0, 1.3))) * vignette;
	float lines = (0.5 + 0.5 * sin((UV.y + TIME * 0.05) * line_count * 6.2831)) * line_strength;
	float grain = noise(floor(UV * vec2(320.0, 180.0)) + floor(TIME * 24.0)) * static_amount;
	float alpha = clamp(vig + lines + grain * 0.9, 0.0, 1.0);
	vec3 color = mix(tint.rgb, vec3(grain), step(0.01, static_amount) * 0.8);
	COLOR = vec4(color, alpha);
}
