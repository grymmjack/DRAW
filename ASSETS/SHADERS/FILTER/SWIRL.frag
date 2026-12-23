// SWIRL - turned more the closer to the middle
// DRAW starter shader. (c) 2026 grymmjack - MIT License
uniform vec2 CENTER;    //$INPUT value=0.5,0.5 label="CENTER" title="ITS MIDDLE"
uniform float ANGLE;    //$INPUT min=-720 max=720 step=5 value=120 label="ANGLE" title="HOW FAR IT TURNS"
uniform float SIZE;     //$INPUT min=1 max=150 step=1 value=60 label="SIZE" title="HOW WIDE, IN PERCENT"
vec4 at(vec2 p) { // the pixel at p (in pixels), clear outside
    if (p.x < 0.0 || p.y < 0.0 || p.x >= uResolution.x || p.y >= uResolution.y) return vec4(0.0);
    return texture2D(uLayer, (floor(p) + 0.5) / uResolution);
}

void main() {
    vec2 m = CENTER * uResolution, p = gl_FragCoord.xy - m; float r = SIZE / 100.0 * min(uResolution.x, uResolution.y), d = length(p) / r;
    if (d < 1.0) { float a = radians(ANGLE) * (1.0 - d) * (1.0 - d); p = mat2(cos(a), sin(a), -sin(a), cos(a)) * p; }
    gl_FragColor = at(p + m);
}
