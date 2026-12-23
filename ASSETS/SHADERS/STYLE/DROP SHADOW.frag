// DROP SHADOW - a shadow behind the layer
// DRAW starter shader. (c) 2026 grymmjack - MIT License
uniform float ANGLE;    //$INPUT min=0 max=360 step=5 value=315 label="ANGLE" title="WHERE IT FALLS: 0 RIGHT, 90 UP, 270 DOWN"
uniform float DISTANCE; //$INPUT min=0 max=64 step=1 value=4 label="DISTANCE" title="HOW FAR IT FALLS"
uniform float SOFT;     //$INPUT min=0 max=16 step=1 value=2 label="SOFT" title="HOW SOFT ITS EDGE IS. 0 IS A HARD PIXEL EDGE"
uniform vec3 COLOR;     //$INPUT value=#000000 label="COLOR" title="ITS COLOR"
uniform float OPACITY;  //$INPUT min=0 max=100 step=1 value=60 label="OPACITY" title="HOW STRONG IT IS"
vec4 at(vec2 p) { // the pixel at p (in pixels), clear outside
    if (p.x < 0.0 || p.y < 0.0 || p.x >= uResolution.x || p.y >= uResolution.y) return vec4(0.0);
    return texture2D(uLayer, (floor(p) + 0.5) / uResolution);
}
vec4 over(vec4 a, vec4 b) { // a over b, straight alpha
    float al = a.a + b.a * (1.0 - a.a);
    return al <= 0.0 ? vec4(0.0) : vec4((a.rgb * a.a + b.rgb * b.a * (1.0 - a.a)) / al, al);
}
float cover(vec2 p) { // how much is opaque around p
    int r = int(SOFT + 0.5); if (r < 1) return at(p).a;
    float s = 0.0, w = 0.0;
    for (int y = -r; y <= r; y++) for (int x = -r; x <= r; x++) {
        float k = max(0.0, 1.0 - length(vec2(float(x), float(y))) / (SOFT + 1.0)); s += k * at(p + vec2(float(x), float(y))).a; w += k;
    }
    return s / w;
}

void main() {
    vec2 p = gl_FragCoord.xy; float a = radians(ANGLE);
    vec2 d = floor(vec2(cos(a), sin(a)) * DISTANCE + 0.5);
    gl_FragColor = over(at(p), vec4(COLOR, cover(p - d) * OPACITY / 100.0));
}
