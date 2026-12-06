#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

// Widths are in view points, so the rim looks the same at any size.
constant float burnEmber = 2.6;
constant float burnChar = 11.0;
constant float burnScorch = 26.0;
constant float burnGlow = 5.0;

static float burnHash(float2 p) {
    float3 q = fract(float3(p.x, p.y, p.x) * float3(0.1031, 0.11369, 0.13787));
    q += dot(q, q.yzx + 19.19);
    return fract((q.x + q.y) * q.z);
}

static float burnNoise(float2 p) {
    float2 i = floor(p);
    float2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(burnHash(i), burnHash(i + float2(1, 0)), f.x),
               mix(burnHash(i + float2(0, 1)), burnHash(i + 1.0), f.x), f.y);
}

static float burnFbm(float2 p) {
    float sum = 0.0;
    float amplitude = 0.5;
    for (int octave = 0; octave < 5; ++octave) {
        sum += amplitude * burnNoise(p);
        p = p * 2.03 + 17.1;
        amplitude *= 0.5;
    }
    return sum / 0.97;
}

static half4 burnOver(half4 above, half4 below) {
    return above + below * (1.0h - above.a);
}

// From cooling red through orange to a white-hot yellow, as heat goes 0 to 1.
static half3 burnHeat(float heat) {
    half3 red = half3(0.62h, 0.07h, 0.02h);
    half3 orange = half3(1.0h, 0.42h, 0.05h);
    half3 yellow = half3(1.0h, 0.86h, 0.45h);
    half3 color = mix(red, orange, half(smoothstep(0.0, 0.55, heat)));
    return mix(color, yellow, half(smoothstep(0.55, 1.0, heat)));
}

// The front rises from the bottom edge, leaning right, along a ragged noise line.
[[ stitchable ]] half4 burnAway(float2 position, SwiftUI::Layer layer,
                                float2 size, float2 origin, float time,
                                float progress) {
    if (progress <= 0.0) return layer.sample(position);
    if (progress >= 1.0) return half4(0.0h);

    float2 direction = normalize(float2(0.32, -1.0));
    float extent = dot(float2(size.x, -size.y), direction);
    float ragged = clamp(0.4 * min(size.x, size.y), 24.0, 140.0);
    float shape = burnFbm(position / 46.0) - 0.5;
    float tatter = burnNoise(position / 5.5) - 0.5;
    float field = dot(position - float2(0.0, size.y), direction)
                + ragged * shape + 6.0 * tatter;

    // The noise rarely strays past 0.3 of its range, so the burn doesn't idle at either end.
    float start = -0.3 * ragged - burnScorch - burnChar;
    float end = extent + 0.3 * ragged + burnGlow * 3.0;
    // Distance ahead of the front: positive is still there, negative is ash.
    float d = field - mix(start, end, progress);

    half4 color = layer.sample(position);
    if (color.a <= 0.0h) return color;
    if (d > burnScorch + burnChar) return color;

    // Flicker follows progress, so it moves while the burn animates.
    float flicker = burnNoise(position / 7.0 + progress * 23.0);

    if (d < 0.0) {
        half glow = half(exp(d / burnGlow) * 0.75);
        half3 hot = burnHeat(0.25 + 0.45 * flicker * exp(d / burnGlow));
        half4 ash = half4(hot, 1.0h) * glow;
        // A few embers keep glowing for a moment after the front passes.
        float2 cell = floor(position / 3.0);
        float2 centre = (cell + 0.3 + 0.4 * float2(burnHash(cell + 1.3), burnHash(cell + 8.1))) * 3.0;
        float speck = 1.0 - smoothstep(0.3, 1.0, length(position - centre));
        float spark = step(0.9, burnHash(cell + 3.7)) * speck;
        float life = 1.0 - smoothstep(0.0, 22.0 + 26.0 * burnHash(cell), -d);
        half4 ember = half4(burnHeat(0.5 + 0.5 * life), 1.0h) * half(spark * life);
        half4 rim = half4(burnHeat(1.0), 1.0h) * half(smoothstep(-0.8, 0.0, d));
        return burnOver(rim, burnOver(ember, ash)) * color.a;
    }

    float ember = burnEmber * (0.7 + 0.8 * burnNoise(position / 9.0));
    float scorch = 1.0 - smoothstep(burnChar, burnChar + burnScorch, d);
    float charred = 1.0 - smoothstep(ember, ember + burnChar, d);
    float heat = 1.0 - smoothstep(0.0, ember, d);

    half3 rgb = color.rgb;
    half luma = dot(rgb, half3(0.299h, 0.587h, 0.114h));
    half3 sepia = half3(0.78h, 0.55h, 0.30h) * luma + half3(0.10h, 0.04h, 0.0h) * color.a;
    rgb = mix(rgb, sepia, half(0.42 * scorch * scorch));
    half3 soot = half3(0.07h, 0.04h, 0.03h) * color.a;
    rgb = mix(rgb, soot, half(0.94 * pow(charred, 1.4)));
    half3 glow = burnHeat(heat * (0.75 + 0.35 * flicker)) * color.a;
    rgb = mix(rgb, glow, half(smoothstep(0.0, 1.0, heat)));
    return half4(rgb, color.a);
}
