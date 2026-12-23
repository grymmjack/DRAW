// WATER - light at the bottom of a pool
// DRAW starter shader. (c) 2026 grymmjack - MIT License
uniform float SIZE;     //$INPUT min=5 max=200 step=1 value=45 label="SIZE"
uniform float SPEED;    //$INPUT min=-5 max=5 step=0.1 value=1 label="SPEED" title="WITH LIVE OR FRAMES"
uniform int BANDS;      //$INPUT min=0 max=32 value=5 label="BANDS" title="STEPS, 0 IS SMOOTH"
uniform vec3 COLOR1;    //$INPUT value=#104070 label="COLOR 1"
uniform vec3 COLOR2;    //$INPUT value=#2080B0 label="COLOR 2"
uniform vec3 COLOR3;    //$INPUT value=#C0F0F0 label="COLOR 3"
vec3 ramp(float t) { t = clamp(t, 0.0, 1.0); return t < 0.5 ? mix(COLOR1, COLOR2, t * 2.0) : mix(COLOR2, COLOR3, t * 2.0 - 1.0); }
float bands(float t) { return BANDS > 1 ? floor(clamp(t, 0.0, 0.9999) * float(BANDS)) / (float(BANDS) - 1.0) : t; }

vec2 spot(vec2 c, float t) { vec2 h = fract(sin(vec2(dot(c, vec2(127.1, 311.7)), dot(c, vec2(269.5, 183.3)))) * 43758.5453); return 0.5 + 0.45 * sin(t + 6.2832 * h); }
float net(vec2 p, float t) { // how far the nearest of the drifting spots is
    vec2 c = floor(p), f = p - c; float d = 9.0;
    for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) { vec2 g = vec2(float(x), float(y)); d = min(d, length(g + spot(c + g, t) - f)); }
    return d;
}
void main() {
    vec2 p = gl_FragCoord.xy / SIZE; float t = uTime * SPEED;
    p += 0.12 * vec2(sin(p.y * 4.0 + t), cos(p.x * 4.0 - t * 0.8));
    float c = min(net(p * 1.4, t), net(p * 1.9 + 17.0, 40.0 - t * 1.2)); gl_FragColor = vec4(ramp(bands(pow(c * 1.55, 2.0))), 1.0);
}
