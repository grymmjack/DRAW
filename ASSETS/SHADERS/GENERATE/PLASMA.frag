// PLASMA - the demo classic
// DRAW starter shader. (c) 2026 grymmjack - MIT License
uniform float SIZE;     //$INPUT min=5 max=200 step=1 value=50 label="SIZE" title="HOW BIG THE BLOBS ARE"
uniform float SPEED;    //$INPUT min=-5 max=5 step=0.1 value=1 label="SPEED" title="WITH LIVE OR FRAMES"
uniform int BANDS;      //$INPUT min=0 max=32 value=12 label="BANDS" title="STEPS, 0 IS SMOOTH"
uniform float TURNS;    //$INPUT min=0.2 max=4 step=0.1 value=1 label="TURNS" title="HOW OFTEN THE COLORS GO ROUND"
uniform float HUE;      //$INPUT min=0 max=360 step=1 value=0 label="HUE" title="WHERE ON THE WHEEL IT STARTS"
vec3 hsv(float h, float s, float v) { return v * mix(vec3(1.0), clamp(abs(fract(h + vec3(0.0, 2.0 / 3.0, 1.0 / 3.0)) * 6.0 - 3.0) - 1.0, 0.0, 1.0), s); }
float bands(float t) { return BANDS > 1 ? floor(clamp(t, 0.0, 0.9999) * float(BANDS)) / (float(BANDS) - 1.0) : t; }

void main() {
    vec2 p = gl_FragCoord.xy / SIZE; float t = uTime * SPEED;
    float v = sin(p.x * 2.0 + t) + sin((p.y * 1.5 + t) * 1.3) + sin((p.x + p.y) * 1.4 + t * 0.7) + sin(length(p - vec2(3.0 + sin(t * 0.5) * 2.0, 2.0 + cos(t * 0.4))) * 2.6 - t);
    gl_FragColor = vec4(hsv(bands(v / 8.0 + 0.5) * TURNS + HUE / 360.0, 0.75, 0.95), 1.0);
}
