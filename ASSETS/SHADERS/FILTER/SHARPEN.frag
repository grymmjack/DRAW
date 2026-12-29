// SHARPEN - crisper
// DRAW starter shader. (c) 2026 grymmjack - MIT License
//$ANTIALIAS OFF
uniform float AMOUNT;   //$INPUT min=0 max=300 step=5 value=80 label="AMOUNT" title="HOW MUCH"
vec4 at(vec2 p) { // the pixel at p (in pixels), clear outside
    if (p.x < 0.0 || p.y < 0.0 || p.x >= uResolution.x || p.y >= uResolution.y) return vec4(0.0);
    return texture2D(uLayer, (floor(p) + 0.5) / uResolution);
}

void main() {
    vec2 p = gl_FragCoord.xy; vec4 c = at(p); vec3 s = vec3(0.0);
    for (int i = 0; i < 4; i++) { vec2 o = i == 0 ? vec2(1.0, 0.0) : i == 1 ? vec2(-1.0, 0.0) : i == 2 ? vec2(0.0, 1.0) : vec2(0.0, -1.0); vec4 t = at(p + o); s += mix(c.rgb, t.rgb, t.a); }
    gl_FragColor = vec4(clamp(c.rgb + (c.rgb - s / 4.0) * AMOUNT / 100.0, 0.0, 1.0), c.a);
}
