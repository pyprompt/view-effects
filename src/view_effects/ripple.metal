#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

// In view points; the Python side passes the same amplitude as max_offset.
constant float rippleWavelength = 34.0;
constant float rippleWidth = 46.0;

// Only the fraction of progress counts: each ripple runs from one whole number
// to the next, still at both ends, so a new one never has to jump back to 0.
[[ stitchable ]] half4 rippleWater(float2 position, SwiftUI::Layer layer,
                                   float2 size, float2 origin, float time,
                                   float progress, float amplitude) {
    float phase = progress - floor(progress);
    // max_offset's margin around the view stays empty.
    if (phase <= 0.0 || any(position < 0.0) || any(position > size)) return layer.sample(position);

    float2 delta = position - origin;
    float distance = length(delta);
    float2 corner = max(origin, size - origin);
    float reach = length(corner) + rippleWidth * 2.0;

    float x = distance - phase * reach;
    float envelope = exp(-(x * x) / (rippleWidth * rippleWidth));
    // Strong at first, calm at the end; zero at the centre, where it has no direction.
    float strength = amplitude * pow(1.0 - phase, 1.6) * smoothstep(0.0, 0.04, phase)
                   * smoothstep(0.0, 18.0, distance);
    float wave = 2.0 * M_PI_F * x / rippleWavelength;
    float2 direction = distance > 0.001 ? delta / distance : float2(0.0);

    float height = sin(wave) * envelope;
    float slope = cos(wave) * envelope;
    // Kept inside the view, so the edges stretch instead of showing what's behind.
    float2 source = clamp(position - direction * height * strength, float2(0.5), size - 0.5);
    half4 color = layer.sample(source);

    // Crests catch the light, troughs darken a little.
    half shade = half(slope * strength / max(amplitude, 0.001));
    color.rgb += color.a * 0.22h * max(shade, 0.0h);
    color.rgb *= 1.0h + 0.18h * min(shade, 0.0h);
    return color;
}
