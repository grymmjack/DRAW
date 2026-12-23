// CRT - a picture tube: lines, a mask, a curve, a dark rim
// DRAW starter shader. (c) 2026 grymmjack - MIT License
uniform float LINES;    //$INPUT min=0 max=100 step=1 value=35 label="LINES" title="HOW DARK BETWEEN THE LINES"
uniform int PITCH;      //$INPUT min=2 max=8 value=2 label="PITCH" title="PIXELS FROM LINE TO LINE"
uniform float MASK;     //$INPUT min=0 max=100 step=1 value=20 label="MASK" title="THE RED GREEN BLUE STRIPES"
uniform float CURVE;    //$INPUT min=0 max=100 step=1 value=15 label="CURVE" title="HOW ROUND THE GLASS IS"
uniform float RIM;      //$INPUT min=0 max=100 step=1 value=30 label="RIM" title="DARKER TO THE EDGES"
uniform float BLEED;    //$INPUT min=0 max=4 step=0.5 value=1 label="BLEED" title="HOW FAR THE COLORS RUN"
void main() {
    vec2 u = vUv * 2.0 - 1.0; u *= 1.0 + dot(u.yx * u.yx, vec2(0.5)) * CURVE / 200.0; vec2 q = u * 0.5 + 0.5;
    if (q.x < 0.0 || q.y < 0.0 || q.x > 1.0 || q.y > 1.0) { gl_FragColor = vec4(0.0, 0.0, 0.0, texture2D(uLayer, vUv).a); return; }
    vec2 d = vec2(BLEED / uResolution.x, 0.0); vec4 c = texture2D(uLayer, q);
    c.r = mix(c.r, texture2D(uLayer, q - d).r, 0.6); c.b = mix(c.b, texture2D(uLayer, q + d).b, 0.6);
    float y = mod(floor(q.y * uResolution.y), float(PITCH)); if (y < 1.0) c.rgb *= 1.0 - LINES / 100.0;
    float x = mod(floor(gl_FragCoord.x), 3.0); vec3 m = vec3(1.0 - MASK / 100.0); if (x < 1.0) m.r = 1.0; else if (x < 2.0) m.g = 1.0; else m.b = 1.0;
    c.rgb *= m * (1.0 + MASK / 200.0 + LINES / 400.0); c.rgb *= 1.0 - RIM / 100.0 * dot(u, u) * 0.5;
    gl_FragColor = vec4(clamp(c.rgb, 0.0, 1.0), c.a);
}
