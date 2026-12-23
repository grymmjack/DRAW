// FIRE - flames from the bottom up
// DRAW starter shader. (c) 2026 grymmjack - MIT License
uniform float HEIGHT;   //$INPUT min=5 max=150 step=1 value=65 label="HEIGHT" title="HOW HIGH, IN PERCENT"
uniform float SIZE;     //$INPUT min=4 max=100 step=1 value=26 label="SIZE" title="HOW BIG THE TONGUES ARE"
uniform float SPEED;    //$INPUT min=-5 max=5 step=0.1 value=1 label="SPEED" title="WITH LIVE OR FRAMES"
uniform int BANDS;      //$INPUT min=0 max=32 value=6 label="BANDS" title="STEPS, 0 IS SMOOTH"
uniform vec3 COLOR1;    //$INPUT value=#500808 label="COLOR 1"
uniform vec3 COLOR2;    //$INPUT value=#FF6010 label="COLOR 2"
uniform vec3 COLOR3;    //$INPUT value=#FFF090 label="COLOR 3"
vec3 ramp(float t) { t = clamp(t, 0.0, 1.0); return t < 0.5 ? mix(COLOR1, COLOR2, t * 2.0) : mix(COLOR2, COLOR3, t * 2.0 - 1.0); }
float hash(vec2 p) { p = fract(p * vec2(0.1031, 0.1030)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x); }
float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
float fbm(vec2 p) { float v = 0.0, a = 0.5; for (int i = 0; i < 5; i++) { v += a * noise(p); p = p * 2.03 + 17.1; a *= 0.5; } return v; }
float bands(float t) { return BANDS > 1 ? floor(clamp(t, 0.0, 0.9999) * float(BANDS)) / (float(BANDS) - 1.0) : t; }

void main() {
    vec2 p = gl_FragCoord.xy; float t = uTime * SPEED, y = p.y / (uResolution.y * HEIGHT / 100.0);
    float n = fbm(vec2(p.x / SIZE, p.y / SIZE * 0.6 - t * 2.2) + fbm(vec2(p.x / SIZE * 1.3, p.y / SIZE - t * 1.4))), v = n * 1.7 - y * 0.95;
    gl_FragColor = v < 0.12 ? vec4(0.0) : vec4(ramp(bands((v - 0.12) * 1.1)), 1.0);
}
