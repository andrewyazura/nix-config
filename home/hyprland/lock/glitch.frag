#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float strength;
    float seed;
    vec2 unit;
};

layout(binding = 1) uniform sampler2D source;

float hash(float band, float salt) {
    return fract(sin(dot(vec3(seed, band, salt), vec3(127.1, 311.7, 74.7))) * 43758.5453);
}

void main() {
    if (strength <= 0.0) {
        fragColor = texture(source, qt_TexCoord0) * qt_Opacity;
        return;
    }

    float row = qt_TexCoord0.y / unit.y;
    float shift = 0.0;
    float top = 0.0;
    for (int band = 0; band < 128; band++) {
        float height = 4.0 + floor(hash(float(band), 0.0) * 25.0);
        if (row < top + height) {
            if (hash(float(band), 1.0) < 0.45 * strength)
                shift = (hash(float(band), 2.0) * 2.0 - 1.0) * 456.0 * 0.12 * strength;
            break;
        }
        top += height;
    }

    float split = max(1.0, floor(456.0 * 0.025 * strength + 0.5));
    float x = qt_TexCoord0.x - shift * unit.x;
    vec4 red = texture(source, vec2(x - split * unit.x, qt_TexCoord0.y));
    vec4 cyan = texture(source, vec2(x + split * unit.x, qt_TexCoord0.y));
    vec4 color = vec4(red.r, cyan.g, cyan.b, max(red.a, cyan.a));

    if (mod(floor(row), 4.0) < 2.0)
        color.rgb *= 1.0 - 0.45 * strength;

    fragColor = color * qt_Opacity;
}
