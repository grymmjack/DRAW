// CHECKERS - a first shader: open it in DRAW (Ctrl+O), then EDIT SOURCE in LAYER PROPERTIES.
// (c) 2026 grymmjack - MIT License
uniform vec3  INK;    //$INPUT value=#FFD040 label="INK"
uniform vec3  PAPER;  //$INPUT value=#402060 label="PAPER"
uniform float SIZE;   //$INPUT min=2 max=64 value=16 step=1 label="SIZE" title="How wide a square is"
uniform float SPIN;   //$INPUT min=0 max=2 value=0.5 label="SPIN" title="Turns with TIME"
uniform vec2  AT;     //$INPUT value=0.5,0.5 label="CENTER"

void main() {
    vec2 p = (vUv - AT) * uResolution;           // pixels from the center
    float a = uTime * SPIN;
    p = vec2(p.x * cos(a) - p.y * sin(a), p.x * sin(a) + p.y * cos(a));
    p = floor(p / SIZE);
    gl_FragColor = vec4(mix(PAPER, INK, mod(p.x + p.y, 2.0)), 1.0);
}
