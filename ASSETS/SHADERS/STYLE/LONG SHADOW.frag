// LONG SHADOW - a flat shadow that runs on
// DRAW starter shader. (c) 2026 grymmjack - MIT License
uniform float ANGLE;    //$INPUT min=0 max=360 step=5 value=315 label="ANGLE" title="WHERE IT FALLS: 0 RIGHT, 90 UP, 270 DOWN"
uniform float DISTANCE; //$INPUT min=0 max=200 step=1 value=40 label="DISTANCE" title="HOW FAR IT FALLS"
uniform vec3 COLOR;     //$INPUT value=#000000 label="COLOR" title="ITS COLOR"
uniform float OPACITY;  //$INPUT min=0 max=100 step=1 value=40 label="OPACITY" title="HOW STRONG IT IS"
uniform bool FADE;      //$INPUT value=1 label="FADES" title="WEAKER FURTHER AWAY"
vec4 at(vec2 p) { // the pixel at p (in pixels), clear outside
    if (p.x < 0.0 || p.y < 0.0 || p.x >= uResolution.x || p.y >= uResolution.y) return vec4(0.0);
    return texture2D(uLayer, (floor(p) + 0.5) / uResolution);
}
vec4 over(vec4 a, vec4 b) { // a over b, straight alpha
    float al = a.a + b.a * (1.0 - a.a);
    return al <= 0.0 ? vec4(0.0) : vec4((a.rgb * a.a + b.rgb * b.a * (1.0 - a.a)) / al, al);
}

void main() {
    vec2 p = gl_FragCoord.xy; float a = radians(ANGLE), s = 0.0; vec2 d = vec2(cos(a), sin(a));
    for (int i = 1; i <= int(DISTANCE); i++) if (at(p - (DRAW_AA == 1 ? d * float(i) : floor(d * float(i) + 0.5))).a > 0.5) { s = FADE ? 1.0 - float(i) / (DISTANCE + 1.0) : 1.0; break; }
    gl_FragColor = over(at(p), vec4(COLOR, s * OPACITY / 100.0));
}
