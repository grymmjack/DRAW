// RASTER BARS - copper bars
// DRAW starter shader. (c) 2026 grymmjack - MIT License
uniform int AMOUNT;     //$INPUT min=1 max=16 value=5 label="AMOUNT" title="HOW MANY"
uniform float SIZE;     //$INPUT min=4 max=80 step=1 value=22 label="SIZE" title="HOW THICK"
uniform float SWING;    //$INPUT min=0 max=100 step=1 value=70 label="SWING" title="HOW FAR THEY GO"
uniform float SPEED;    //$INPUT min=-5 max=5 step=0.1 value=1 label="SPEED" title="WITH LIVE OR FRAMES"
uniform float HUE;      //$INPUT min=0 max=360 step=1 value=0 label="HUE"
uniform bool CLEAR;     //$INPUT value=0 label="CLEAR" title="NOTHING BEHIND THEM"
vec3 hsv(float h, float s, float v) { return v * mix(vec3(1.0), clamp(abs(fract(h + vec3(0.0, 2.0 / 3.0, 1.0 / 3.0)) * 6.0 - 3.0) - 1.0, 0.0, 1.0), s); }

void main() {
    vec4 c = CLEAR ? vec4(0.0) : vec4(0.0, 0.0, 0.0, 1.0); float best = -2.0;
    for (int i = 0; i < AMOUNT; i++) {
        float a = uTime * SPEED * 2.0 + float(i) * 0.75, y = uResolution.y * (0.5 + sin(a) * SWING / 220.0), d = abs(gl_FragCoord.y - y) / (SIZE * 0.5);
        if (d < 1.0 && cos(a) > best) { best = cos(a); float l = floor((1.0 - d) * 7.0 + 1.0) / 8.0; c = vec4(hsv(float(i) / float(AMOUNT) + HUE / 360.0, 1.0 - max(0.0, l - 0.7) * 2.6, min(1.0, l * 1.35)), 1.0); }
    }
    gl_FragColor = c;
}
