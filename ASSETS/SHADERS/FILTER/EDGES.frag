// EDGES - only the lines between colors
// DRAW starter shader. (c) 2026 grymmjack - MIT License
//$ANTIALIAS OFF
uniform vec3 INK;       //$INPUT value=#000000 label="INK" title="THE LINES"
uniform vec3 PAPER;     //$INPUT value=#FFFFFF label="PAPER" title="THE REST"
uniform float LIMIT;    //$INPUT min=1 max=100 step=1 value=20 label="LIMIT" title="HOW DIFFERENT COLORS HAVE TO BE"
uniform bool KEEP;      //$INPUT value=0 label="KEEP" title="THE PICTURE STAYS UNDER THE LINES"
vec4 at(vec2 p) { // the pixel at p (in pixels), clear outside
    if (p.x < 0.0 || p.y < 0.0 || p.x >= uResolution.x || p.y >= uResolution.y) return vec4(0.0);
    return texture2D(uLayer, (floor(p) + 0.5) / uResolution);
}

void main() {
    vec2 p = gl_FragCoord.xy; vec4 c = at(p), r = at(p + vec2(1.0, 0.0)), d = at(p - vec2(0.0, 1.0));
    float e = max(length(c.rgb * c.a - r.rgb * r.a) + abs(c.a - r.a), length(c.rgb * c.a - d.rgb * d.a) + abs(c.a - d.a));
    bool l = e > LIMIT / 60.0; gl_FragColor = vec4(l ? INK : KEEP ? c.rgb : PAPER, l ? max(c.a, 1.0) : c.a);
}
