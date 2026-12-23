// SYNTH GRID - a neon horizon
// DRAW starter shader. (c) 2026 grymmjack - MIT License
uniform float HORIZON;  //$INPUT min=10 max=90 step=1 value=45 label="HORIZON" title="HOW HIGH IT IS"
uniform float GRID;     //$INPUT min=2 max=40 step=1 value=12 label="GRID" title="HOW MANY LINES"
uniform float SPEED;    //$INPUT min=-5 max=5 step=0.1 value=1 label="SPEED" title="WITH LIVE OR FRAMES"
uniform vec3 LINE;      //$INPUT value=#FF40C0 label="LINE"
uniform vec3 GROUND;    //$INPUT value=#180830 label="GROUND"
uniform vec3 SKYTOP;    //$INPUT value=#100828 label="SKY TOP"
uniform vec3 SKYLOW;    //$INPUT value=#F05080 label="SKY LOW"
uniform bool SUN;       //$INPUT value=1 label="SUN"
void main() {
    vec2 p = vec2(gl_FragCoord.x - uResolution.x * 0.5, gl_FragCoord.y - floor(uResolution.y * HORIZON / 100.0)); vec3 c;
    if (p.y < 0.0) {
        float z = 1.0 / (-p.y + 0.5), x = p.x * z * GRID * 0.5, d = z * uResolution.y * 1.5 + uTime * SPEED * 2.0;
        float lx = abs(fract(x + 0.5) - 0.5) / (z * GRID * 0.5), lz = floor(d) != floor(uResolution.y * 1.5 / (-p.y + 1.5) + uTime * SPEED * 2.0) ? 0.0 : 9.0;
        c = (lx < 0.7 || lz < 0.5) ? mix(LINE, GROUND, clamp(z * 1.5, 0.0, 0.8)) : GROUND;
    } else {
        float t = floor(p.y / (uResolution.y * (1.0 - HORIZON / 100.0)) * 10.0) / 10.0; c = mix(SKYLOW, SKYTOP, sqrt(t)); float r = uResolution.y * 0.24; vec2 s = p - vec2(0.0, r * 0.75);
        if (SUN && length(s) < r && (s.y > 0.0 || mod(floor(-s.y), 6.0) > 1.0 + floor(-s.y / r * 3.0))) c = mix(vec3(1.0, 0.25, 0.45), vec3(1.0, 0.9, 0.35), floor((s.y / r * 0.5 + 0.5) * 8.0) / 8.0);
    }
    gl_FragColor = vec4(c, 1.0);
}
