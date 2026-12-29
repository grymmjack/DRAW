// BLUR - soft
// DRAW starter shader. (c) 2026 grymmjack - MIT License
//$ANTIALIAS OFF
uniform float SIZE;     //$INPUT min=0 max=16 step=0.5 value=2 label="SIZE" title="HOW MUCH"
uniform int KIND;       //$INPUT choices="ROUND,ACROSS,UP AND DOWN" value=0 label="KIND" title="EVERY WAY OR ONE WAY"
void main() {
    vec4 s = vec4(0.0); float w = 0.0; int r = int(ceil(SIZE * 1.5)), rx = KIND == 2 ? 0 : r, ry = KIND == 1 ? 0 : r;
    for (int y = -ry; y <= ry; y++) for (int x = -rx; x <= rx; x++) {
        vec2 o = vec2(float(x), float(y)); float k = exp(-dot(o, o) / max(0.01, SIZE * SIZE * 0.7)); vec4 c = texture2D(uLayer, vUv + o / uResolution);
        s += vec4(c.rgb * c.a, c.a) * k; w += k;
    }
    gl_FragColor = s.a > 0.0 ? vec4(s.rgb / s.a, s.a / w) : vec4(0.0);
}
