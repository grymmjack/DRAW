// EMBOSS - pressed in metal
// DRAW starter shader. (c) 2026 grymmjack - MIT License
//$ANTIALIAS OFF
uniform float ANGLE;    //$INPUT min=0 max=360 step=5 value=135 label="ANGLE" title="WHERE THE LIGHT COMES FROM"
uniform float DEPTH;    //$INPUT min=0 max=500 step=10 value=150 label="DEPTH" title="HOW DEEP"
uniform vec3 METAL;     //$INPUT value=#808080 label="METAL" title="ITS COLOR"
uniform bool KEEP;      //$INPUT value=0 label="KEEP" title="THE PICTURE'S OWN COLORS"
vec4 at(vec2 p) { // the pixel at p (in pixels), clear outside
    if (p.x < 0.0 || p.y < 0.0 || p.x >= uResolution.x || p.y >= uResolution.y) return vec4(0.0);
    return texture2D(uLayer, (floor(p) + 0.5) / uResolution);
}

void main() {
    vec2 p = gl_FragCoord.xy; float a = radians(ANGLE); vec2 d = floor(vec2(cos(a), sin(a)) + 0.5); vec4 c = at(p), x = at(p + d), y = at(p - d);
    vec3 g = vec3(0.30, 0.59, 0.11); float l = (dot(y.rgb, g) * y.a - dot(x.rgb, g) * x.a) * DEPTH / 100.0;
    gl_FragColor = vec4(clamp((KEEP ? c.rgb : METAL) + l, 0.0, 1.0), c.a);
}
