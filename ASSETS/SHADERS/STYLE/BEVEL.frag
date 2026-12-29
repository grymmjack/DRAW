// BEVEL - raised edges: light on one side, shade on the other
// DRAW starter shader. (c) 2026 grymmjack - MIT License
//$ANTIALIAS OFF
uniform int SIZE;       //$INPUT min=1 max=12 value=2 label="SIZE" title="HOW WIDE THE EDGE IS"
uniform float ANGLE;    //$INPUT min=0 max=360 step=5 value=135 label="ANGLE" title="WHERE THE LIGHT COMES FROM: 0 RIGHT, 90 ABOVE"
uniform vec3 LIGHT;     //$INPUT value=#FFFFFF label="LIGHT" title="THE LIT EDGE"
uniform vec3 SHADE;     //$INPUT value=#000000 label="SHADE" title="THE OTHER EDGE"
uniform float POWER;    //$INPUT min=0 max=100 step=1 value=50 label="POWER" title="HOW STRONG"
uniform bool SUNK;      //$INPUT value=0 label="SUNK" title="PRESSED IN, NOT RAISED"
vec4 at(vec2 p) { // the pixel at p (in pixels), clear outside
    if (p.x < 0.0 || p.y < 0.0 || p.x >= uResolution.x || p.y >= uResolution.y) return vec4(0.0);
    return texture2D(uLayer, (floor(p) + 0.5) / uResolution);
}

void main() {
    vec2 p = gl_FragCoord.xy, g = vec2(0.0); vec4 c = at(p);
    for (int i = 1; i <= SIZE; i++) {
        float k = float(i);
        g += vec2(at(p - vec2(k, 0.0)).a - at(p + vec2(k, 0.0)).a, at(p - vec2(0.0, k)).a - at(p + vec2(0.0, k)).a);
    }
    float a = radians(ANGLE), l = dot(g, vec2(cos(a), sin(a))) / float(SIZE); if (SUNK) l = -l;
    c.rgb = mix(c.rgb, l > 0.0 ? LIGHT : SHADE, clamp(abs(l), 0.0, 1.0) * POWER / 100.0);
    gl_FragColor = c;
}
