// CODE RAIN - falling characters
// DRAW starter shader. (c) 2026 grymmjack - MIT License
uniform float SIZE;     //$INPUT min=4 max=32 step=1 value=8 label="SIZE" title="HOW BIG A CHARACTER IS"
uniform float SPEED;    //$INPUT min=-5 max=5 step=0.1 value=1 label="SPEED" title="WITH LIVE OR FRAMES"
uniform vec3 COLOR;     //$INPUT value=#30FF60 label="COLOR"
uniform float LENGTH;   //$INPUT min=2 max=40 step=1 value=14 label="LENGTH" title="HOW LONG A TRAIL IS"
uniform bool CLEAR;     //$INPUT value=0 label="CLEAR" title="NO BLACK BEHIND IT"
float hash(vec2 p) { p = fract(p * vec2(0.1031, 0.1030)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x); }

void main() {
    vec2 q = gl_FragCoord.xy / SIZE, c = floor(q), g = floor(fract(q) * vec2(5.0, 7.0)); float rows = ceil(uResolution.y / SIZE) + LENGTH, h = hash(vec2(c.x, 3.0));
    float head = mod(uTime * SPEED * (6.0 + h * 10.0) + h * 97.0, rows), d = head - (uResolution.y / SIZE - c.y), l = d < 0.0 || d > LENGTH ? 0.0 : 1.0 - d / LENGTH;
    float s = floor(uTime * SPEED * 3.0 * hash(c + 9.0)); bool ink = g.x < 4.0 && g.y > 0.0 && hash(vec2(g.x < 2.0 ? g.x : 3.0 - g.x, g.y) + c * 7.0 + s) > 0.45;
    vec3 k = d < 1.0 && l > 0.0 ? mix(COLOR, vec3(1.0), 0.7) : COLOR * (0.25 + 0.75 * l); float o = ink ? step(0.001, l) : 0.0; gl_FragColor = CLEAR ? vec4(k, o) : vec4(k * o, 1.0);
}
