shader_type canvas_item;

uniform int transition_type = 0; // 0 = Fade, 1 = Iris
uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform float aspect_ratio = 1.77778;
uniform vec2 center = vec2(0.5, 0.5);

void fragment() {
    float alpha = progress;

    if (transition_type == 1) {
        vec2 corrected_uv = (UV - center) * vec2(aspect_ratio, 1.0);
        float distance_from_center = length(corrected_uv);

        float max_radius = length(vec2(aspect_ratio * 0.5, 0.5));
        float radius = mix(max_radius + 0.02, 0.0, progress);

        alpha = smoothstep(
            radius - 0.005,
            radius + 0.005,
            distance_from_center
        );
    }

    COLOR = vec4(0.0, 0.0, 0.0, alpha);
}