// GLASS - what is under the layer, blurred and tinted in its shape
// DRAW starter shader. (c) 2026 grymmjack - MIT License
//$ANTIALIAS OFF
uniform float SIZE;     //$INPUT min=1 max=12 step=1 value=5 label="BLUR" title="HOW BLURRED IT IS"
uniform vec3 TINT;      //$INPUT value=#FFFFFF label="TINT" title="ITS TINT"
uniform float AMOUNT;   //$INPUT min=0 max=100 step=1 value=25 label="AMOUNT" title="HOW MUCH TINT"
void main() {
    vec4 s = vec4(0.0); int r = int(SIZE); float n = 0.0;
    for (int y = -r; y <= r; y++) for (int x = -r; x <= r; x++) { vec4 c = texture2D(uCanvas, vUv + vec2(float(x), float(y)) / uResolution); s += vec4(c.rgb * c.a, c.a); n += 1.0; }
    vec3 c = s.a > 0.0 ? s.rgb / s.a : TINT;
    gl_FragColor = vec4(mix(c, TINT, AMOUNT / 100.0), texture2D(uLayer, vUv).a * mix(s.a / n, 1.0, AMOUNT / 100.0));
}
