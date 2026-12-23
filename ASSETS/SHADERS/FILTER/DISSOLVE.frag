// DISSOLVE - it burns away
// DRAW starter shader. (c) 2026 grymmjack - MIT License
uniform float DONE;     //$INPUT min=0 max=100 step=1 value=40 label="DONE" title="HOW MUCH IS GONE"
uniform float SIZE;     //$INPUT min=1 max=64 step=1 value=12 label="SIZE" title="HOW BIG THE HOLES ARE"
uniform float RIM;      //$INPUT min=0 max=30 step=1 value=8 label="RIM" title="THE GLOWING EDGE"
uniform vec3 HOT;       //$INPUT value=#FFC040 label="HOT" title="ITS COLOR"
uniform float SPEED;    //$INPUT min=-100 max=100 step=1 value=0 label="SPEED" title="PERCENT A SECOND, WITH LIVE OR FRAMES"
float hash(vec2 p) { p = fract(p * vec2(0.1031, 0.1030)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x); }
float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
float fbm(vec2 p) { float v = 0.0, a = 0.5; for (int i = 0; i < 5; i++) { v += a * noise(p); p = p * 2.03 + 17.1; a *= 0.5; } return v; }

void main() {
    vec4 c = texture2D(uLayer, vUv); float n = clamp((fbm(gl_FragCoord.xy / SIZE) - 0.12) / 0.74, 0.0, 0.999), d = clamp(DONE + SPEED * uTime, 0.0, 100.0) / 100.0;
    if (n < d) { gl_FragColor = vec4(0.0); return; }
    if (d > 0.0 && n < d + RIM / 100.0) c.rgb = mix(HOT, HOT * 0.5, (n - d) / (RIM / 100.0));
    gl_FragColor = c;
}
