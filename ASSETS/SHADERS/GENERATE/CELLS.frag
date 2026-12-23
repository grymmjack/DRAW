// CELLS - cracked earth, scales, stained glass
// DRAW starter shader. (c) 2026 grymmjack - MIT License
uniform float SIZE;     //$INPUT min=4 max=120 step=1 value=28 label="SIZE" title="HOW BIG A CELL IS"
uniform int LOOK;       //$INPUT choices="STAINED GLASS,CRACKS,BUBBLES" value=0 label="LOOK"
uniform float SPEED;    //$INPUT min=-5 max=5 step=0.1 value=1 label="SPEED" title="WITH LIVE OR FRAMES"
uniform vec3 COLOR1;    //$INPUT value=#203060 label="COLOR 1"
uniform vec3 COLOR2;    //$INPUT value=#40A0C0 label="COLOR 2"
uniform vec3 COLOR3;    //$INPUT value=#F0E8C0 label="COLOR 3"
vec3 ramp(float t) { t = clamp(t, 0.0, 1.0); return t < 0.5 ? mix(COLOR1, COLOR2, t * 2.0) : mix(COLOR2, COLOR3, t * 2.0 - 1.0); }
uniform vec3 LINE;      //$INPUT value=#101018 label="LINE" title="BETWEEN THE CELLS"
uniform int SEED;       //$INPUT min=0 max=999 value=1 label="SEED" title="ANOTHER ONE"
float hash(vec2 p) { p = fract(p * vec2(0.1031, 0.1030)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x); }

void main() {
    vec2 q = gl_FragCoord.xy / SIZE, c = floor(q), id = vec2(0.0); float a = 9.0, b = 9.0;
    for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
        vec2 o = c + vec2(float(x), float(y)), h = vec2(hash(o + float(SEED)), hash(o + float(SEED) + 41.0));
        float d = length(q - o - 0.5 - 0.42 * sin(uTime * SPEED + h * 6.2832)); if (d < a) { b = a; a = d; id = h; } else if (d < b) b = d;
    }
    float e = (b - a) * SIZE; vec3 k = LOOK == 2 ? ramp(1.0 - a) : LOOK == 1 ? COLOR2 * (0.8 + 0.25 * id.x) : ramp(id.x);
    gl_FragColor = vec4(LOOK < 2 && e < 1.5 ? LINE : k, 1.0);
}
