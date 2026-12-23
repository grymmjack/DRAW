// RAYS - a comic book sunburst
// DRAW starter shader. (c) 2026 grymmjack - MIT License
uniform vec2 CENTER;    //$INPUT value=0.5,0.5 label="CENTER" title="ITS MIDDLE"
uniform int AMOUNT;     //$INPUT min=2 max=64 value=12 label="AMOUNT"
uniform float SPIN;     //$INPUT min=-180 max=180 step=1 value=15 label="SPIN" title="DEGREES A SECOND"
uniform vec3 COLOR1;    //$INPUT value=#FFD040 label="COLOR 1"
uniform vec3 COLOR2;    //$INPUT value=#F08020 label="COLOR 2"
uniform float HOLE;     //$INPUT min=0 max=100 step=1 value=0 label="HOLE" title="CLEAR IN THE MIDDLE, IN PERCENT"
void main() {
    vec2 p = gl_FragCoord.xy - CENTER * uResolution; if (length(p) < HOLE / 200.0 * uResolution.y) { gl_FragColor = vec4(0.0); return; }
    float a = atan(p.y, p.x) / 6.2831853 + uTime * SPIN / 360.0; gl_FragColor = vec4(fract(a * float(AMOUNT)) < 0.5 ? COLOR1 : COLOR2, 1.0);
}
