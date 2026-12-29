// WAVE - it waves like a flag
// DRAW starter shader. (c) 2026 grymmjack - MIT License
uniform float SIZE;     //$INPUT min=0 max=32 step=0.5 value=4 label="SIZE" title="HOW FAR IT MOVES"
uniform float LENGTH;   //$INPUT min=4 max=200 step=1 value=40 label="LENGTH" title="FROM WAVE TO WAVE"
uniform float SPEED;    //$INPUT min=0 max=10 step=0.1 value=2 label="SPEED" title="WITH LIVE OR FRAMES"
uniform int WAY;        //$INPUT choices="SIDEWAYS,UP AND DOWN,BOTH" value=0 label="WAY" title="WHICH WAY IT MOVES"
vec4 at(vec2 p) { // the pixel at p (in pixels), clear outside
    if (p.x < 0.0 || p.y < 0.0 || p.x >= uResolution.x || p.y >= uResolution.y) return vec4(0.0);
    return texture2D(uLayer, (floor(p) + 0.5) / uResolution);
}

void main() {
    vec2 p = gl_FragCoord.xy, o = vec2(sin(p.y * 6.2832 / LENGTH + uTime * SPEED), sin(p.x * 6.2832 / LENGTH + uTime * SPEED)) * SIZE;
    if (WAY == 0) o.y = 0.0; if (WAY == 1) o.x = 0.0;
    gl_FragColor = at(p + (DRAW_AA == 1 ? o : floor(o + 0.5)));
}
