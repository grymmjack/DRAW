// FRACTAL - Mandelbrot and Julia
// DRAW starter shader. (c) 2026 grymmjack - MIT License
uniform float ZOOM;     //$INPUT min=0 max=14 step=0.1 value=0 label="ZOOM" title="HOW CLOSE"
uniform vec2 MIDDLE;    //$INPUT value=0.5,0.5 label="MOVE" title="DRAG THE PICTURE'S MIDDLE"
uniform int KIND;       //$INPUT choices="MANDELBROT,JULIA" value=0 label="KIND"
uniform float SHAPE;    //$INPUT min=0 max=360 step=1 value=120 label="SHAPE" title="WHICH JULIA"
uniform float HUE;      //$INPUT min=0 max=360 step=1 value=210 label="HUE"
uniform float SPIN;     //$INPUT min=0 max=100 step=1 value=10 label="CYCLE" title="COLORS THAT RUN"
vec3 hsv(float h, float s, float v) { return v * mix(vec3(1.0), clamp(abs(fract(h + vec3(0.0, 2.0 / 3.0, 1.0 / 3.0)) * 6.0 - 3.0) - 1.0, 0.0, 1.0), s); }

void main() {
    vec2 u = uResolution / min(uResolution.x, uResolution.y), z = (gl_FragCoord.xy / uResolution - 0.5) * u * 2.6 / pow(2.0, ZOOM), m = (0.5 - MIDDLE) * 3.0, c; float a = radians(SHAPE), n = 0.0;
    z += m; if (KIND == 0) { c = z - vec2(0.6, 0.0); z = vec2(0.0); } else c = 0.7885 * vec2(cos(a), sin(a));
    for (int i = 0; i < 160; i++) { z = vec2(z.x * z.x - z.y * z.y, 2.0 * z.x * z.y) + c; if (dot(z, z) > 16.0) break; n += 1.0; }
    gl_FragColor = vec4(n >= 160.0 ? vec3(0.0) : hsv(HUE / 360.0 + n / 40.0 - uTime * SPIN / 100.0, 0.7, clamp(0.35 + n / 24.0, 0.0, 1.0)), 1.0);
}
