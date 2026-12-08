#include <flutter/runtime_effect.glsl>

uniform vec2 u_size;
uniform vec4 u_bar_rect;
uniform float u_dpr;
uniform float u_is_dark;
uniform float u_active_center_norm;
uniform float u_pill_half_norm;
uniform float u_border_radius;
uniform float u_is_full_width;
uniform float u_inner_pad_x;
uniform float u_inner_pad_y;
uniform float u_safe_bottom;

uniform sampler2D u_texture_input;

out vec4 frag_color;

float sdRoundedBox(vec2 p, vec2 b, float r) {
  vec2 q = abs(p) - b + vec2(r);
  return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r;
}

float sdRoundedBox4(vec2 p, vec2 b, vec4 r) {
  // r = (topRight, bottomRight, topLeft, bottomLeft)
  r.xy = (p.x > 0.0) ? r.xy : r.zw;
  r.x  = (p.y > 0.0) ? r.y  : r.x;
  vec2 q = abs(p) - b + r.x;
  return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r.x;
}

vec2 toTexUv(vec2 uv) {
  vec2 clamped = clamp(uv, vec2(0.002), vec2(0.998));
#ifdef IMPELLER_TARGET_OPENGLES
  clamped.y = 1.0 - clamped.y;
#endif
  return clamped;
}

void main() {
  vec2 safeSize = max(u_size, vec2(1.0));
  vec2 fragPx = FlutterFragCoord().xy;
  vec2 uv = fragPx / safeSize;

  float dpr = max(u_dpr, 1.0);

  // Detect cropped local texture vs full-screen texture (allows blur padding on local FBOs)
  bool hasValidBarRect = u_bar_rect.z > 10.0 && u_bar_rect.w > 10.0;
  bool isLocalTexture = !hasValidBarRect ||
      (safeSize.y < u_bar_rect.w * 2.2);

  vec2 barOrigin = isLocalTexture ? ((safeSize - u_bar_rect.zw) * 0.5) : u_bar_rect.xy;
  vec2 barSize = hasValidBarRect ? u_bar_rect.zw : safeSize;
  if (isLocalTexture && (!hasValidBarRect || abs(safeSize.x - u_bar_rect.z) < 2.0)) {
    barOrigin = vec2(0.0);
    barSize = safeSize;
  }
  vec2 barHalf = max(barSize * 0.5, vec2(1.0));
  vec2 barCenter = barOrigin + barHalf;

  vec2 localPx = fragPx - barCenter;
  float maxR = min(barHalf.x, barHalf.y);
  float r = u_border_radius > 0.5 ? min(u_border_radius, maxR) : maxR;
  vec4 cornerRadii = u_is_full_width > 0.5
      ? vec4(r, 0.0, r, 0.0)
      : vec4(r);
  float sdf = sdRoundedBox4(localPx, barHalf, cornerRadii);

  // 2D outward edge normal via SDF gradient
  vec2 eps = vec2(max(1.0, 1.5 * dpr), 0.0);
  float gx = sdRoundedBox4(localPx + eps.xy, barHalf, cornerRadii) -
             sdRoundedBox4(localPx - eps.xy, barHalf, cornerRadii);
  float gy = sdRoundedBox4(localPx + eps.yx, barHalf, cornerRadii) -
             sdRoundedBox4(localPx - eps.yx, barHalf, cornerRadii);
  vec2 normal2D = normalize(vec2(gx, gy) + vec2(0.0001));

  // 3D curved glass dome height & normal along bevel (zRadius ~ 18dp)
  float bevelWidth = max(8.0, 18.0 * dpr);
  float rimT = clamp(1.0 - (-sdf / bevelWidth), 0.0, 1.0);
  float curveZ = sqrt(max(0.004, 1.0 - (rimT * rimT * 0.92)));
  vec3 N = normalize(vec3(normal2D * (rimT * 1.55), curveZ));

  // Active tab liquid droplet 3D bevel normal
  float innerPadXPx = max(0.0, u_inner_pad_x);
  float innerPadYPx = max(0.0, u_inner_pad_y);
  float safeBottomPx = (u_is_full_width > 0.5) ? max(0.0, u_safe_bottom) : 0.0;
  float pillAreaBottom = barOrigin.y + barSize.y - safeBottomPx;
  float pillAreaHeight = max(28.0 * dpr, pillAreaBottom - barOrigin.y);
  float pillCenterY = barOrigin.y + pillAreaHeight * 0.5;
  vec2 pillHalf = vec2(
    max(18.0 * dpr, u_pill_half_norm * max(1.0, barSize.x - innerPadXPx * 2.0)),
    max(14.0 * dpr, pillAreaHeight * 0.5 - innerPadYPx)
  );
  float pillCenterX = barOrigin.x + innerPadXPx +
      u_active_center_norm * max(1.0, barSize.x - innerPadXPx * 2.0);
  vec2 pillCenter = vec2(pillCenterX, pillCenterY);
  vec2 pillDelta = fragPx - pillCenter;
  float pillSdf = sdRoundedBox(pillDelta, pillHalf, pillHalf.y);
  float pillBevel = max(5.0, 10.0 * dpr);
  float pillRimT = clamp(1.0 - (abs(pillSdf) / pillBevel), 0.0, 1.0);
  float insidePill = clamp(1.0 - smoothstep(-2.0 * dpr, 2.0 * dpr, pillSdf), 0.0, 1.0);
  vec2 pillDir = normalize(pillDelta + vec2(0.0001));
  vec3 pillN = normalize(vec3(pillDir * (pillRimT * 0.85), sqrt(max(0.01, 1.0 - pillRimT * pillRimT * 0.7))));

  // Physical Snell's Law refraction (glass IOR ~ 1.52) with smooth outer-corner fold
  // so strong 28dp liquid bending wraps around rounded ends without jumping over edge text.
  vec3 viewIncident = vec3(0.0, 0.0, -1.0);
  vec3 refractedRay = refract(viewIncident, N, 1.0 / 1.52);
  vec3 pillRay = refract(viewIncident, pillN, 1.0 / 1.42);

  float glassThicknessPx = 28.0 * dpr;
  float rimBend = rimT * (1.18 - 0.42 * rimT * rimT);
  vec2 offsetPx = (refractedRay.xy * glassThicknessPx * (0.25 + 0.75 * rimBend)) +
                  (pillRay.xy * (12.0 * dpr) * (pillRimT + insidePill * 0.25));
  vec2 refractUv = offsetPx / safeSize;

  // Chromatic dispersion along steep curved refraction edges (R/G/B wavelength split)
  float dispPx = ((rimT * rimT * 3.4) + (pillRimT * 1.4)) * dpr;
  vec2 dispUv = normal2D * (dispPx / safeSize);
  vec3 refracted;
  refracted.r = texture(u_texture_input, toTexUv(uv + refractUv + dispUv)).r;
  refracted.g = texture(u_texture_input, toTexUv(uv + refractUv)).g;
  refracted.b = texture(u_texture_input, toTexUv(uv + refractUv - dispUv)).b;

  // Two-light Blinn-Phong specular reflection + grazing-angle Fresnel
  vec3 V = vec3(0.0, 0.0, 1.0);
  vec3 L1 = normalize(vec3(-0.62, -0.72, 0.32)); // Top-left key light
  vec3 L2 = normalize(vec3(0.66, 0.68, 0.30));   // Bottom-right rim light
  vec3 H1 = normalize(L1 + V);
  vec3 H2 = normalize(L2 + V);

  float specSharp1 = pow(max(dot(N, H1), 0.0), 42.0);
  float specBroad1 = pow(max(dot(N, H1), 0.0), 16.0);
  float specSharp2 = pow(max(dot(N, H2), 0.0), 32.0);

  float pillSpec = pow(max(dot(pillN, H1), 0.0), 32.0) * pillRimT;
  float fresnel = pow(1.0 - max(dot(N, V), 0.0), 3.0) * rimT;

  float reflection =
      (specSharp1 * 0.54) +
      (specBroad1 * 0.05) +
      (specSharp2 * 0.34) +
      (fresnel * 0.30) +
      (pillSpec * 0.28);

  if (u_is_dark > 0.5) {
    vec3 crystal = mix(refracted * 1.18, vec3(0.14, 0.16, 0.22), 0.03);
    crystal += vec3(reflection * 0.72);
    frag_color = vec4(clamp(crystal, 0.0, 1.0), 1.0);
  } else {
    vec3 crystal = mix(refracted * 1.01, vec3(0.99, 0.995, 1.0), 0.05);
    // Preserve full Apple specular sheen on white while preventing corner whiteout over text/stars.
    float luma = dot(refracted, vec3(0.299, 0.587, 0.114));
    float cornerHighlight = reflection * mix(0.26, 0.66, smoothstep(0.25, 0.92, luma));
    crystal += vec3(cornerHighlight);
    frag_color = vec4(clamp(crystal, 0.0, 1.0), 1.0);
  }
}
