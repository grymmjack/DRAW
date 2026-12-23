// LAVA LAMP - blobs that melt together
// DRAW starter shader. (c) 2026 grymmjack - MIT License
uniform int AMOUNT;     //$INPUT min=2 max=16 value=8 label="AMOUNT"
uniform float SIZE;     //$INPUT min=2 max=40 step=1 value=14 label="SIZE" title="IN PERCENT"
uniform float SPEED;    //$INPUT min=-5 max=5 step=0.1 value=1 label="SPEED" title="WITH LIVE OR FRAMES"
uniform int BANDS;      //$INPUT min=0 max=32 value=5 label="BANDS" title="STEPS, 0 IS SMOOTH"
uniform vec3 COLOR1;    //$INPUT value=#701040 label="COLOR 1"
uniform vec3 COLOR2;    //$INPUT value=#F06020 label="COLOR 2"
uniform vec3 COLOR3;    //$INPUT value=#FFE070 label="COLOR 3"
vec3 ramp(float t) { t = clamp(t, 0.0, 1.0); return t < 0.5 ? mix(COLOR1, COLOR2, t * 2.0) : mix(COLOR2, COLOR3, t * 2.0 - 1.0); }
uniform bool CLEAR;     //$INPUT value=1 label="CLEAR" title="NOTHING BEHIND THEM"
float bands(float t) { return BANDS > 1 ? floor(clamp(t, 0.0, 0.9999) * float(BANDS)) / (float(BANDS) - 1.0) : t; }

void main() {
    vec2 p = gl_FragCoord.xy / uResolution.y; float a = uResolution.x / uResolution.y, v = 0.0;
    for (int i = 0; i < AMOUNT; i++) { float k = float(i); vec2 c = vec2(a * (0.5 + 0.4 * sin(k * 2.4 + uTime * SPEED * (0.25 + k * 0.03))), 0.5 + 0.42 * sin(k * 1.7 + uTime * SPEED * (0.35 + k * 0.05))); float r = SIZE / 100.0 * (0.6 + 0.4 * sin(k * 5.0)); v += r * r / max(0.0001, dot(p - c, p - c)); }
    gl_FragColor = v < 1.0 ? (CLEAR ? vec4(0.0) : vec4(COLOR1 * 0.35, 1.0)) : vec4(ramp(bands(clamp((v - 1.0) * 0.45, 0.0, 1.0))), 1.0);
}
