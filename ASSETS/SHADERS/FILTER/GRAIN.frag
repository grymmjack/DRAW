// GRAIN - film grain
// DRAW starter shader. (c) 2026 grymmjack - MIT License
uniform float AMOUNT;   //$INPUT min=0 max=100 step=1 value=15 label="AMOUNT" title="HOW MUCH"
uniform int SIZE;       //$INPUT min=1 max=8 value=1 label="SIZE" title="HOW BIG A GRAIN IS"
uniform bool COLORS;    //$INPUT value=0 label="COLORS" title="COLORED GRAIN"
uniform float SPEED;    //$INPUT min=0 max=30 step=1 value=12 label="SPEED" title="CHANGES A SECOND"
float hash(vec2 p) { p = fract(p * vec2(0.1031, 0.1030)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x); }

void main() {
    vec4 c = texture2D(uLayer, vUv); vec2 p = floor(gl_FragCoord.xy / float(SIZE)) + floor(uTime * SPEED) * 13.7;
    vec3 n = COLORS ? vec3(hash(p), hash(p + 57.0), hash(p + 113.0)) : vec3(hash(p));
    gl_FragColor = vec4(clamp(c.rgb + (n - 0.5) * AMOUNT / 50.0, 0.0, 1.0), c.a);
}
