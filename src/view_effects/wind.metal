#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

// Coordinates are in view points, so speck size stays consistent at any scale.
static float windHash(float2 p) {
    float3 q = fract(float3(p.x, p.y, p.x) * float3(0.1031, 0.11369, 0.13787));
    q += dot(q, q.yzx + 19.19);
    return fract((q.x + q.y) * q.z);
}

static float windNoise(float2 p) {
    float2 i = floor(p);
    float2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(windHash(i), windHash(i + float2(1, 0)), f.x),
               mix(windHash(i + float2(0, 1)), windHash(i + 1.0), f.x), f.y);
}

static float windRelease(float2 p, float plane) {
    return plane + 0.015 * (windNoise(p * 0.11) - 0.5)
                 + 0.012 * (windHash(floor(p * 0.8)) - 0.5);
}

static half4 windOver(half4 above, half4 below) {
    return above + below * (1.0h - above.a);
}

static half4 windDust(float2 p, SwiftUI::Layer layer, float2 size,
                      float2 origin, float2 slope, float progress,
                      float2 velocity, float cell, float seed) {
    // Invert the linear part of p = source + velocity * (progress - release).
    // Edge noise and flutter have a bounded displacement, so only nearby
    // source cells need checking instead of searching every particle.
    float approximateAge = (progress - 0.40 - dot(p - origin, slope)) /
                           (1.0 - dot(velocity, slope));
    if (approximateAge < -0.035 || approximateAge > 0.54) return half4(0.0h);
    float2 base = floor((p - velocity * approximateAge) / cell);
    half4 result = half4(0.0h);

    for (int y = -1; y <= 1; ++y) {
        for (int x = -1; x <= 1; ++x) {
            float2 id = base + float2(x, y);
            float2 key = id + seed;
            float choice = windHash(key + 11.4);
            if (choice > (seed > 0.0 ? 0.56 : 0.84)) continue;
            float2 rnd = float2(windHash(key), windHash(key + 7.3));
            float2 source = (id + 0.18 + rnd * 0.64) * cell;
            if (any(source < 0.0) || any(source >= size)) continue;

            float release = windRelease(source, 0.40 + dot(source - origin, slope));
            float age = progress - release;
            float life = mix(0.24, 0.49, windHash(key + 53.1));
            if (age <= 0.0 || age >= life) continue;
            float travel = age / life;
            // A slight, seeded flutter across the stream; zero at liftoff.
            float flutter = sin(age * (20.0 + rnd.x * 17.0)) * rnd.y * 1.3;
            float2 delta = p - source - velocity * age - float2(0.35, 1.0) * flutter;
            float2 along = normalize(velocity + float2(0.0, (rnd.x - 0.5) * 55.0));
            float2 across = float2(-along.y, along.x);
            float radius = mix(0.58, seed > 0.0 ? 1.55 : 1.16, rnd.y);
            radius *= mix(1.0, 0.60, travel);
            float grain = length(float2(dot(delta, along) / (radius * (1.1 + 1.55 * travel)),
                                        dot(delta, across) / radius));
            float coverage = (1.0 - smoothstep(0.55, 1.30, grain))
                           * smoothstep(0.0, 0.028, age)
                           * (1.0 - smoothstep(0.31, 1.0, travel));
            if (coverage <= 0.001) continue;
            result = windOver(layer.sample(source) * half(coverage), result);
        }
    }
    return result;
}

[[ stitchable ]] half4 windDisintegrate(float2 position, SwiftUI::Layer layer,
                                       float2 size, float2 origin, float time,
                                       float progress) {
    if (progress <= 0.0) return layer.sample(position);
    if (progress >= 1.0) return half4(0.0h);

    float2 slope = float2(0.27, -0.48) / max(size, float2(1.0));
    float release = windRelease(position, 0.40 + dot(position - origin, slope));
    half keep = half(smoothstep(-0.006, 0.006, release - progress));
    half4 intact = layer.sample(position) * keep;
    if (progress < 0.02) return intact;

    // Smaller flecks travel faster than the heavier flakes.
    float span = min(380.0, min(size.x, size.y));
    half4 fine = windDust(position, layer, size, origin, slope, progress,
                          span * float2(0.94, -0.34), 4.8, 0.0);
    half4 flakes = windDust(position, layer, size, origin, slope, progress,
                            span * float2(0.65, -0.14), 6.7, 37.0);
    half4 dust = windOver(fine, flakes) * half(1.0 - smoothstep(0.88, 1.0, progress));
    return windOver(intact, dust);
}
