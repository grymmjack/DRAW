// STROKE - a line around the layer, or along the inside of its edge
// DRAW starter shader. (c) 2026 grymmjack - MIT License
//$ANTIALIAS OWN
uniform int SIZE;       //$INPUT min=1 max=16 value=1 label="SIZE" title="HOW THICK, IN PIXELS"
uniform vec3 COLOR;     //$INPUT value=#000000 label="COLOR" title="ITS COLOR"
uniform int WHERE;      //$INPUT choices="OUTSIDE,INSIDE,BOTH" value=0 label="WHERE" title="OUTSIDE ITS EDGE, INSIDE, OR BOTH"
uniform bool SQUARE;    //$INPUT value=0 label="CORNERS" title="SQUARE CORNERS: ONE PIXEL ALSO TURNS THE CORNER"
vec4 at(vec2 p) { // the pixel at p (in pixels), clear outside
    if (p.x < 0.0 || p.y < 0.0 || p.x >= uResolution.x || p.y >= uResolution.y) return vec4(0.0);
    return texture2D(uLayer, (floor(p) + 0.5) / uResolution);
}
vec4 over(vec4 a, vec4 b) { // a over b, straight alpha
    float al = a.a + b.a * (1.0 - a.a);
    return al <= 0.0 ? vec4(0.0) : vec4((a.rgb * a.a + b.rgb * b.a * (1.0 - a.a)) / al, al);
}

void main() {
    vec2 p = gl_FragCoord.xy; vec4 c = at(p); bool in_ = c.a > 0.5, hit = false, edge = false; float k = 0.0;
    int r = SIZE + (DRAW_AA == 1 && !SQUARE ? 1 : 0);
    for (int y = -r; y <= r; y++) for (int x = -r; x <= r; x++) {
        vec2 o = vec2(float(x), float(y)); bool near = SQUARE || dot(o, o) <= float(SIZE * SIZE) + 0.5;
        if (DRAW_AA == 0 && !near) continue;
        if ((at(p + o).a > 0.5) == in_) continue;
        if (dot(o, o) < 2.5) edge = true;
        if (near) hit = true; // soft: how much of this pixel is within SIZE of that one's edge
        k = max(k, SQUARE ? 1.0 : clamp(float(SIZE) + 0.5 - length(max(abs(o) - 0.5, 0.0)), 0.0, 1.0));
    }
    if (DRAW_AA == 0) k = hit ? 1.0 : 0.0;
    if (WHERE != 1) c = over(c, vec4(COLOR, !in_ ? k : DRAW_AA == 1 && edge ? 1.0 : 0.0)); // (soft edges have the line under them)
    if (in_ && WHERE != 0) c.rgb = mix(c.rgb, COLOR, k);
    gl_FragColor = c;
}
