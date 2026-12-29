// PIXELATE - bigger pixels
// DRAW starter shader. (c) 2026 grymmjack - MIT License
//$ANTIALIAS OFF
uniform int SIZE;       //$INPUT min=1 max=64 value=4 label="SIZE" title="HOW BIG A PIXEL IS"
uniform bool MIDDLE;    //$INPUT value=1 label="MIDDLE" title="THE COLOR IN ITS MIDDLE, NOT THE AVERAGE"
void main() {
    float n = float(SIZE); vec2 p = floor(gl_FragCoord.xy / n) * n; vec4 s = vec4(0.0);
    if (MIDDLE) { gl_FragColor = texture2D(uLayer, (p + floor(n / 2.0) + 0.5) / uResolution); return; }
    for (int y = 0; y < SIZE; y++) for (int x = 0; x < SIZE; x++) { vec4 c = texture2D(uLayer, (p + vec2(float(x), float(y)) + 0.5) / uResolution); s += vec4(c.rgb * c.a, c.a); }
    gl_FragColor = s.a > 0.0 ? vec4(s.rgb / s.a, floor(s.a / (n * n) + 0.5)) : vec4(0.0);
}
