// HOLOGRAM - a ghost made of lines
// DRAW starter shader. (c) 2026 grymmjack - MIT License
//$ANTIALIAS OFF
uniform vec3 COLOR;     //$INPUT value=#40E0FF label="COLOR" title="ITS LIGHT"
uniform float LINES;    //$INPUT min=2 max=16 step=1 value=3 label="LINES" title="PIXELS FROM LINE TO LINE"
uniform float SPEED;    //$INPUT min=-60 max=60 step=1 value=12 label="SPEED" title="HOW FAST THEY RUN"
uniform float FLICKER;  //$INPUT min=0 max=100 step=1 value=25 label="FLICKER" title="HOW UNSTEADY IT IS"
float hash(vec2 p) { p = fract(p * vec2(0.1031, 0.1030)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x); }

void main() {
    vec4 c = texture2D(uLayer, vUv); float l = dot(c.rgb, vec3(0.30, 0.59, 0.11)), y = gl_FragCoord.y + uTime * SPEED;
    float k = mod(floor(y), LINES) < 1.0 ? 0.35 : 1.0; k *= 1.0 - FLICKER / 100.0 * hash(vec2(floor(uTime * 15.0), 3.0));
    float bar = smoothstep(0.92, 1.0, sin(y * 0.05)); gl_FragColor = vec4(clamp(COLOR * (0.35 + l * 0.9 + bar * 0.5), 0.0, 1.0), c.a * k * 0.9);
}
