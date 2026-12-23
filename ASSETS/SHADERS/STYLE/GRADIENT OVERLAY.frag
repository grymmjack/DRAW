// GRADIENT OVERLAY - a gradient in the shape of the layer
// DRAW starter shader. (c) 2026 grymmjack - MIT License
uniform vec3 FROM;      //$INPUT value=#FFE060 label="FROM" title="ITS FIRST COLOR"
uniform vec3 TO;        //$INPUT value=#E02060 label="TO" title="ITS LAST COLOR"
uniform float ANGLE;    //$INPUT min=0 max=360 step=5 value=270 label="ANGLE" title="WHICH WAY IT RUNS: 0 RIGHT, 90 UP, 270 DOWN"
uniform int BANDS;      //$INPUT min=0 max=32 value=0 label="BANDS" title="STEPS, 0 IS SMOOTH"
uniform bool DITHER;    //$INPUT value=0 label="DITHER" title="THE STEPS DITHERED INTO EACH OTHER"
float bayer(vec2 p) { // 4 x 4 ordered dither, 0 - 1
    p = mod(floor(p), 4.0); vec2 h = floor(p / 2.0), l = mod(p, 2.0);
    float a = l.x * 2.0 + l.y * 3.0 - l.x * l.y * 4.0, b = h.x * 2.0 + h.y * 3.0 - h.x * h.y * 4.0;
    return (a * 4.0 + b + 0.5) / 16.0;
}

void main() {
    float a = radians(ANGLE), t; vec2 d = vec2(cos(a), sin(a));
    t = dot(vUv - 0.5, d) / (abs(d.x) + abs(d.y)) + 0.5;
    if (BANDS > 1) { float n = float(BANDS) - 1.0; t = t * n; t = DITHER ? floor(t + bayer(gl_FragCoord.xy)) : floor(t + 0.5); t /= n; }
    gl_FragColor = vec4(mix(FROM, TO, clamp(t, 0.0, 1.0)), texture2D(uLayer, vUv).a);
}
