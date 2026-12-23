// STROKE - a line around the layer, or along the inside of its edge
// DRAW starter shader. (c) 2026 grymmjack - MIT License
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
    vec2 p = gl_FragCoord.xy; vec4 c = at(p); bool in_ = c.a > 0.5, hit = false;
    for (int y = -SIZE; y <= SIZE; y++) for (int x = -SIZE; x <= SIZE; x++) {
        vec2 o = vec2(float(x), float(y)); if (!SQUARE && dot(o, o) > float(SIZE * SIZE) + 0.5) continue;
        if ((at(p + o).a > 0.5) != in_) hit = true;
    }
    if (hit && !in_ && WHERE != 1) c = over(c, vec4(COLOR, 1.0));
    if (hit && in_ && WHERE != 0) c.rgb = COLOR;
    gl_FragColor = c;
}
