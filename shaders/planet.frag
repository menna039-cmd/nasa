#include <flutter/runtime_effect.glsl>
// Draws the AstroDaily planet: a lit gas giant with moving clouds, a glowing
// atmosphere and rings that cast shadows. Runs on the GPU for every pixel.
precision highp float;

uniform vec2 uCenter;
uniform float uRadius;
uniform float uRoll;   // rotation on the screen
uniform float uTime;

out vec4 fragColor;

const float TILT = 0.33; // how much we look at the rings from above

float hash(vec3 p) {
  p = fract(p * 0.3183099 + 0.1);
  p *= 17.0;
  return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float noise(vec3 x) {
  vec3 i = floor(x);
  vec3 f = fract(x);
  f = f * f * (3.0 - 2.0 * f);
  return mix(
      mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x),
          mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y),
      mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x),
          mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y),
      f.z);
}

float clouds(vec3 p) {
  return 0.55 * noise(p) + 0.28 * noise(p * 2.1 + 3.1) + 0.17 * noise(p * 4.3 + 7.7);
}

// Ring density at a distance from the planet centre.
float ring(float d) {
  float edge = smoothstep(1.34, 1.42, d) * (1.0 - smoothstep(2.18, 2.26, d));
  float gap = 1.0 - 0.9 * smoothstep(1.86, 1.88, d) * (1.0 - smoothstep(1.93, 1.95, d));
  float lines = 0.62 + 0.38 * noise(vec3(d * 34.0, 0.5, 0.5));
  float inner = mix(0.35, 1.0, smoothstep(1.42, 1.62, d));
  return edge * gap * lines * inner;
}

void main() {
  vec2 p = (FlutterFragCoord().xy - uCenter) / uRadius;
  p.y = -p.y;
  float c = cos(uRoll);
  float s = sin(uRoll);
  p = vec2(c * p.x - s * p.y, s * p.x + c * p.y);

  // The light stays at the upper left of the screen while the planet rolls.
  vec3 light = normalize(vec3(-0.62, 0.5, 0.6));
  light.xy = vec2(c * light.x - s * light.y, s * light.x + c * light.y);

  float ct = cos(TILT);
  float st = -sin(TILT);
  float r = length(p);
  float aa = 1.5 / uRadius;
  vec4 color = vec4(0.0);

  // Atmosphere glow around the lit side.
  float side = clamp(dot(p / max(r, 0.001), light.xy) * 0.65 + 0.45, 0.0, 1.0);
  float glow = exp(-max(r - 1.0, 0.0) * 5.5) * side * 0.5;
  color = vec4(vec3(0.22, 0.75, 0.68) * glow, glow * 0.6);

  float z = sqrt(max(1.0 - r * r, 0.0));
  float disc = 1.0 - smoothstep(1.0 - aa, 1.0 + aa, r);

  if (disc > 0.0) {
    vec3 n = vec3(p, z);
    vec3 q = vec3(n.x, n.y * ct - n.z * st, n.y * st + n.z * ct);
    vec3 l = vec3(light.x, light.y * ct - light.z * st, light.y * st + light.z * ct);

    float a = uTime * 0.06;
    vec3 w = vec3(cos(a) * q.x + sin(a) * q.z, q.y, cos(a) * q.z - sin(a) * q.x);
    float swirl = clouds(vec3(w.x * 2.2, w.y * 7.0, w.z * 2.2) + vec3(0.0, uTime * 0.015, 0.0));
    float band = q.y * 4.6 + (swirl - 0.5) * 1.5;
    float b1 = 0.5 + 0.5 * sin(band * 2.6);
    float b2 = 0.5 + 0.5 * sin(band * 5.7 + 1.3);

    // Hubble palette: oxygen teal, sulphur gold, hydrogen rust.
    vec3 base = mix(vec3(0.95, 0.70, 0.34), vec3(0.98, 0.88, 0.68), b2);
    base = mix(base, vec3(0.74, 0.33, 0.17), smoothstep(0.62, 1.0, b1) * 0.85);
    base = mix(base, vec3(0.16, 0.50, 0.49), smoothstep(0.42, 0.95, abs(q.y) + (swirl - 0.5) * 0.35));
    base *= 0.82 + 0.36 * swirl;

    float day = smoothstep(-0.12, 0.85, dot(n, light));
    // Shadow of the rings on the clouds.
    float t = -q.y / l.y;
    if (t > 0.0) day *= 1.0 - 0.72 * ring(length((q + l * t).xz));

    vec3 lit = base * (day * 1.12 + 0.018);
    float rim = pow(1.0 - z, 3.0);
    lit += vec3(0.30, 0.90, 0.80) * rim * (day * 0.75 + 0.05);
    color = mix(color, vec4(lit, 1.0), disc);
  }

  // Rings: find where this pixel meets the ring plane.
  float depth = p.y * ct / st;
  float d = length(vec2(p.x, p.y / st));
  float density = ring(d);
  if (density > 0.0 && (r > 1.0 || depth > z)) {
    vec3 x = vec3(p, depth);
    float along = dot(x, light);
    float away = sqrt(max(dot(x, x) - along * along, 0.0));
    float shade = along < 0.0 ? smoothstep(0.94, 1.06, away) : 1.0;
    vec3 dust = mix(vec3(0.96, 0.80, 0.55), vec3(0.62, 0.80, 0.76), smoothstep(1.5, 2.2, d));
    float alpha = density * 0.88;
    color = mix(color, vec4(dust * (0.06 + 0.94 * shade), 1.0), alpha);
  }

  fragColor = color;
}
