// OUTER GLOW - light around the layer
// DRAW starter shader. (c) 2026 grymmjack - MIT License
//$ANTIALIAS OFF
uniform float SIZE;     //$INPUT min=1 max=24 step=1 value=6 label="SIZE" title="HOW FAR IT REACHES"
uniform vec3 COLOR;     //$INPUT value=#40C0FF label="COLOR" title="ITS COLOR"
uniform float POWER;    //$INPUT min=0 max=300 step=5 value=120 label="POWER" title="HOW STRONG IT IS"
vec4 at(vec2 p) { // the pixel at p (in pixels), clear outside
    if (p.x < 0.0 || p.y < 0.0 || p.x >= uResolution.x || p.y >= uResolution.y) return vec4(0.0);
    return texture2D(uLayer, (floor(p) + 0.5) / uResolution);
}
vec4 over(vec4 a, vec4 b) { // a over b, straight alpha
    float al = a.a + b.a * (1.0 - a.a);
    return al <= 0.0 ? vec4(0.0) : vec4((a.rgb * a.a + b.rgb * b.a * (1.0 - a.a)) / al, al);
}
float near(vec2 p, float want) { // 0 - 1: how close the closest pixel is that is opaque (want 1) or clear (want 0)
    float b = 1e9; int r = int(SIZE);
    for (int y = -r; y <= r; y++) for (int x = -r; x <= r; x++) {
        vec2 o = vec2(float(x), float(y)); if ((at(p + o).a > 0.5) == (want > 0.5)) b = min(b, dot(o, o));
    }
    return clamp(1.0 - sqrt(b) / (SIZE + 1.0), 0.0, 1.0);
}

void main() {
    vec2 p = gl_FragCoord.xy; float g = near(p, 1.0);
    gl_FragColor = over(at(p), vec4(COLOR, clamp(g * g * POWER / 100.0, 0.0, 1.0)));
}
