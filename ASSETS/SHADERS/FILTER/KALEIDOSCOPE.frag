// KALEIDOSCOPE - one slice, mirrored round
// DRAW starter shader. (c) 2026 grymmjack - MIT License
uniform vec2 CENTER;    //$INPUT value=0.5,0.5 label="CENTER" title="ITS MIDDLE"
uniform int SLICES;     //$INPUT min=1 max=24 value=6 label="SLICES" title="HOW MANY"
uniform float ANGLE;    //$INPUT min=0 max=360 step=1 value=0 label="ANGLE" title="WHICH PART IT SHOWS"
uniform float SPIN;     //$INPUT min=-180 max=180 step=1 value=20 label="SPIN" title="DEGREES A SECOND"
void main() {
    vec2 p = gl_FragCoord.xy - CENTER * uResolution; float n = 3.14159265 / float(SLICES), a = mod(atan(p.y, p.x), n * 2.0), r = length(p);
    a = abs(a - n) + radians(ANGLE + SPIN * uTime); vec2 q = CENTER + vec2(cos(a), sin(a)) * r / uResolution;
    gl_FragColor = texture2D(uLayer, abs(mod(q + 1.0, 2.0) - 1.0));
}
