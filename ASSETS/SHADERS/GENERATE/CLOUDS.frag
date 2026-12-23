// CLOUDS - a sky, or smoke
// DRAW starter shader. (c) 2026 grymmjack - MIT License
uniform float SIZE;     //$INPUT min=5 max=300 step=1 value=70 label="SIZE" title="HOW BIG THEY ARE"
uniform float COVER;    //$INPUT min=0 max=100 step=1 value=50 label="COVER" title="HOW MUCH SKY THEY HIDE"
uniform float SPEED;    //$INPUT min=-5 max=5 step=0.1 value=1 label="SPEED" title="WITH LIVE OR FRAMES"
uniform int BANDS;      //$INPUT min=0 max=32 value=5 label="BANDS" title="STEPS, 0 IS SMOOTH"
uniform vec3 SKY;       //$INPUT value=#3070C0 label="SKY"
uniform vec3 CLOUD;     //$INPUT value=#FFFFFF label="CLOUD"
uniform bool NOSKY;     //$INPUT value=0 label="NO SKY" title="ONLY THE CLOUDS, THE REST CLEAR"
float hash(vec2 p) { p = fract(p * vec2(0.1031, 0.1030)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x); }
float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
float fbm(vec2 p) { float v = 0.0, a = 0.5; for (int i = 0; i < 5; i++) { v += a * noise(p); p = p * 2.03 + 17.1; a *= 0.5; } return v; }
float bands(float t) { return BANDS > 1 ? floor(clamp(t, 0.0, 0.9999) * float(BANDS)) / (float(BANDS) - 1.0) : t; }

void main() {
    vec2 p = gl_FragCoord.xy / SIZE + vec2(uTime * SPEED * 0.2, 0.0); float n = fbm(p + fbm(p * 1.7 + uTime * SPEED * 0.05));
    float k = bands(smoothstep(1.0 - COVER / 100.0 - 0.15, 1.0 - COVER / 100.0 + 0.35, n)); gl_FragColor = NOSKY ? vec4(CLOUD, k) : vec4(mix(SKY, CLOUD, k), 1.0);
}
