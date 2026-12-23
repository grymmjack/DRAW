// ROTOZOOM - what is under the layer, turned and tiled
// DRAW starter shader. (c) 2026 grymmjack - MIT License
uniform float ANGLE;    //$INPUT min=0 max=360 step=1 value=20 label="ANGLE"
uniform float ZOOM;     //$INPUT min=10 max=400 step=5 value=60 label="ZOOM" title="IN PERCENT"
uniform float SPIN;     //$INPUT min=-180 max=180 step=1 value=30 label="SPIN" title="DEGREES A SECOND"
uniform float PULSE;    //$INPUT min=0 max=100 step=1 value=30 label="PULSE" title="IT BREATHES"
void main() {
    float a = radians(ANGLE + SPIN * uTime), z = 100.0 / ZOOM * (1.0 + PULSE / 100.0 * sin(uTime * 1.3)); vec2 p = gl_FragCoord.xy - uResolution * 0.5;
    gl_FragColor = texture2D(uCanvas, fract(mat2(cos(a), sin(a), -sin(a), cos(a)) * p * z / uResolution + 0.5));
}
