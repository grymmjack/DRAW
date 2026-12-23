// HALFTONE - printed dots
// DRAW starter shader. (c) 2026 grymmjack - MIT License
uniform float SIZE;     //$INPUT min=2 max=32 step=1 value=5 label="SIZE" title="FROM DOT TO DOT"
uniform float ANGLE;    //$INPUT min=0 max=90 step=1 value=30 label="ANGLE" title="HOW THE GRID IS TURNED"
uniform vec3 INK;       //$INPUT value=#101020 label="INK" title="THE DOTS"
uniform vec3 PAPER;     //$INPUT value=#F4ECD8 label="PAPER" title="BETWEEN THEM"
uniform bool COLORS;    //$INPUT value=0 label="COLORS" title="THE DOTS IN THE PICTURE'S OWN COLORS"
void main() {
    float a = radians(ANGLE); mat2 m = mat2(cos(a), sin(a), -sin(a), cos(a)); vec2 q = m * gl_FragCoord.xy, c = (floor(q / SIZE) + 0.5) * SIZE;
    vec4 t = texture2D(uLayer, (c * m) / uResolution), s = texture2D(uLayer, vUv); float l = 1.0 - dot(t.rgb, vec3(0.30, 0.59, 0.11));
    bool dot_ = length(q - c) < sqrt(l * t.a) * SIZE * 0.72;
    gl_FragColor = vec4(dot_ ? (COLORS ? t.rgb : INK) : PAPER, s.a);
}
