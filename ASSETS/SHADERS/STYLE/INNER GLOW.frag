// INNER GLOW - light from its edges inwards
// DRAW starter shader. (c) 2026 grymmjack - MIT License
//$ANTIALIAS OFF
uniform float SIZE;     //$INPUT min=1 max=24 step=1 value=6 label="SIZE" title="HOW FAR IT REACHES"
uniform vec3 COLOR;     //$INPUT value=#FFF0A0 label="COLOR" title="ITS COLOR"
uniform float POWER;    //$INPUT min=0 max=300 step=5 value=120 label="POWER" title="HOW STRONG IT IS"
vec4 at(vec2 p) { // the pixel at p (in pixels), clear outside
    if (p.x < 0.0 || p.y < 0.0 || p.x >= uResolution.x || p.y >= uResolution.y) return vec4(0.0);
    return texture2D(uLayer, (floor(p) + 0.5) / uResolution);
}
float near(vec2 p, float want) { // 0 - 1: how close the closest pixel is that is opaque (want 1) or clear (want 0)
    float b = 1e9; int r = int(SIZE);
    for (int y = -r; y <= r; y++) for (int x = -r; x <= r; x++) {
        vec2 o = vec2(float(x), float(y)); if ((at(p + o).a > 0.5) == (want > 0.5)) b = min(b, dot(o, o));
    }
    return clamp(1.0 - sqrt(b) / (SIZE + 1.0), 0.0, 1.0);
}

void main() {
    vec2 p = gl_FragCoord.xy; vec4 c = at(p); float g = near(p, 0.0);
    gl_FragColor = vec4(mix(c.rgb, COLOR, clamp(g * g * POWER / 100.0, 0.0, 1.0)), c.a);
}
