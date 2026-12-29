// HUE SATURATION - turns the colors around the wheel
// DRAW starter shader. (c) 2026 grymmjack - MIT License
//$ANTIALIAS OFF
uniform float HUE;      //$INPUT min=-180 max=180 step=1 value=0 label="HUE" title="DEGREES AROUND THE COLOR WHEEL"
uniform float SATURATION; //$INPUT min=0 max=300 step=5 value=100 label="SATURATION" title="0 IS GREY, 100 AS IT IS"
uniform float BRIGHT;   //$INPUT min=-100 max=100 step=1 value=0 label="BRIGHT" title="LIGHTER OR DARKER"
uniform float CONTRAST; //$INPUT min=0 max=300 step=5 value=100 label="CONTRAST" title="100 AS IT IS"
uniform float SPIN;     //$INPUT min=0 max=360 step=5 value=0 label="SPIN" title="DEGREES A SECOND, WITH LIVE OR FRAMES"
void main() {
    vec4 c = texture2D(uLayer, vUv); float a = radians(HUE + SPIN * uTime), s = sin(a), k = cos(a); vec3 v = c.rgb;
    v = v * k + cross(vec3(0.57735), v) * s + vec3(0.57735) * dot(vec3(0.57735), v) * (1.0 - k);
    v = mix(vec3(dot(v, vec3(0.30, 0.59, 0.11))), v, SATURATION / 100.0);
    v = (v - 0.5) * CONTRAST / 100.0 + 0.5 + BRIGHT / 100.0;
    gl_FragColor = vec4(clamp(v, 0.0, 1.0), c.a);
}
