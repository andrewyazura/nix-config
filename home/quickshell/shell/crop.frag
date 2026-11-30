#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 origin;
    vec2 pixels;
    vec2 sourceSize;
};

layout(binding = 1) uniform sampler2D source;

vec4 texel(vec2 p) {
    if (p.x < 0.0 || p.y < 0.0 || p.x >= sourceSize.x || p.y >= sourceSize.y)
        return vec4(0.0);
    return floor(texture(source, (p + 0.5) / sourceSize) * 255.0 + 0.5);
}

void main() {
    vec2 position = floor(qt_TexCoord0 * pixels) + origin;
    vec2 base = floor(position);
    vec2 dist = floor((position - base) * 128.0) * 2.0;
    vec2 inverse = 256.0 - dist;

    vec4 sum = texel(base) * inverse.x * inverse.y
        + texel(base + vec2(1.0, 0.0)) * dist.x * inverse.y
        + texel(base + vec2(0.0, 1.0)) * inverse.x * dist.y
        + texel(base + vec2(1.0, 1.0)) * dist.x * dist.y;

    fragColor = floor(sum / 65536.0) / 255.0;
}
