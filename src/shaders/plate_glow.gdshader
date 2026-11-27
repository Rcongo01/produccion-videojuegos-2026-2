// res://src/shaders/plate_glow.gdshader
// Lab 12 (Reto 2): resplandor animado alrededor del plato. Equivale al brillo del horno: se
// muestra mientras hay un alimento en camino al plato. La intensidad late con sin(TIME), así
// que GDScript no tiene que actualizar ningún parámetro en cada fotograma.
shader_type canvas_item;

uniform vec4 glow_color : source_color = vec4(1.0, 0.86, 0.35, 1.0);
// Radios en coordenadas UV (0.5 = borde del rectángulo)
uniform float inner_radius : hint_range(0.0, 0.5) = 0.37;
uniform float outer_radius : hint_range(0.0, 0.5) = 0.5;
uniform float pulse_speed : hint_range(0.0, 10.0) = 3.0;
uniform float min_intensity : hint_range(0.0, 1.0) = 0.45;

void fragment() {
	float dist = distance(UV, vec2(0.5));
	// 0 dentro del plato, sube en el borde y se desvanece hacia afuera
	float ring = smoothstep(inner_radius - 0.02, inner_radius + 0.01, dist)
		* (1.0 - smoothstep(inner_radius + 0.01, outer_radius, dist));
	float pulse = mix(min_intensity, 1.0, 0.5 + 0.5 * sin(TIME * pulse_speed));
	COLOR = vec4(glow_color.rgb, glow_color.a * ring * pulse);
}
