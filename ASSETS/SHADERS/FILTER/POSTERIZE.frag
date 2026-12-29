// POSTERIZE - fewer steps a channel
// DRAW starter shader. (c) 2026 grymmjack - MIT License
//$ANTIALIAS OFF
uniform int LEVELS;     //$INPUT min=2 max=32 value=4 label="LEVELS" title="STEPS IN RED, GREEN AND BLUE"
uniform float DITHER;   //$INPUT min=0 max=100 step=1 value=0 label="DITHER" title="HOW MUCH THE STEPS MIX"
float bayer(vec2 p) { // 4 x 4 ordered dither, 0 - 1
    p = mod(floor(p), 4.0); vec2 h = floor(p / 2.0), l = mod(p, 2.0);
    float a = l.x * 2.0 + l.y * 3.0 - l.x * l.y * 4.0, b = h.x * 2.0 + h.y * 3.0 - h.x * h.y * 4.0;
    return (a * 4.0 + b + 0.5) / 16.0;
}

void main() {
    vec4 c = texture2D(uLayer, vUv); float n = float(LEVELS) - 1.0;
    c.rgb = floor(c.rgb * n + 0.5 + (bayer(gl_FragCoord.xy) - 0.5) * DITHER / 100.0) / n; gl_FragColor = vec4(clamp(c.rgb, 0.0, 1.0), c.a);
}
