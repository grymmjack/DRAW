// REFLECTION - a mirror image below it, fading
// DRAW starter shader. (c) 2026 grymmjack - MIT License
uniform float LINE;     //$INPUT min=0 max=1 step=0.01 value=0.35 label="LINE" title="WHERE THE GROUND IS: 0 BOTTOM, 1 TOP"
uniform float LENGTH;   //$INPUT min=1 max=100 step=1 value=35 label="LENGTH" title="HOW FAR IT SHOWS, IN PERCENT OF THE PICTURE"
uniform float OPACITY;  //$INPUT min=0 max=100 step=1 value=50 label="OPACITY" title="HOW STRONG"
uniform float WAVE;     //$INPUT min=0 max=8 step=0.5 value=0 label="WAVE" title="WATER: HOW MUCH IT WOBBLES"
vec4 at(vec2 p) { // the pixel at p (in pixels), clear outside
    if (p.x < 0.0 || p.y < 0.0 || p.x >= uResolution.x || p.y >= uResolution.y) return vec4(0.0);
    return texture2D(uLayer, (floor(p) + 0.5) / uResolution);
}
vec4 over(vec4 a, vec4 b) { // a over b, straight alpha
    float al = a.a + b.a * (1.0 - a.a);
    return al <= 0.0 ? vec4(0.0) : vec4((a.rgb * a.a + b.rgb * b.a * (1.0 - a.a)) / al, al);
}

void main() {
    vec2 p = gl_FragCoord.xy; vec4 c = at(p); float g = floor(LINE * uResolution.y), d = g - p.y;
    if (d > 0.0) {
        float o = max(0.0, 1.0 - d / (LENGTH / 100.0 * uResolution.y));
        vec4 r = at(vec2(p.x + sin(d * 0.6 + uTime * 3.0) * WAVE, g + d)); r.a *= o * OPACITY / 100.0; c = over(c, r);
    }
    gl_FragColor = c;
}
