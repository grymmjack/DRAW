// GRADIENT MAP - dark to light becomes three colors
// DRAW starter shader. (c) 2026 grymmjack - MIT License
//$ANTIALIAS OFF
uniform vec3 DARK;      //$INPUT value=#1A1040 label="DARK" title="FOR WHAT IS DARK"
uniform vec3 MIDDLE;    //$INPUT value=#E03070 label="MIDDLE" title="FOR WHAT IS IN BETWEEN"
uniform vec3 LIGHT;     //$INPUT value=#FFF0B0 label="LIGHT" title="FOR WHAT IS LIGHT"
uniform int BANDS;      //$INPUT min=0 max=16 value=0 label="BANDS" title="STEPS, 0 IS SMOOTH"
void main() {
    vec4 c = texture2D(uLayer, vUv); float t = dot(c.rgb, vec3(0.30, 0.59, 0.11));
    if (BANDS > 1) t = floor(t * float(BANDS) * 0.9999) / (float(BANDS) - 1.0);
    gl_FragColor = vec4(t < 0.5 ? mix(DARK, MIDDLE, t * 2.0) : mix(MIDDLE, LIGHT, t * 2.0 - 1.0), c.a);
}
