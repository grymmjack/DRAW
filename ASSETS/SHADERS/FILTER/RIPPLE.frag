// RIPPLE - rings on water
// DRAW starter shader. (c) 2026 grymmjack - MIT License
uniform vec2 CENTER;    //$INPUT value=0.5,0.5 label="CENTER" title="ITS MIDDLE"
uniform float SIZE;     //$INPUT min=0 max=32 step=0.5 value=4 label="SIZE" title="HOW FAR IT MOVES"
uniform float LENGTH;   //$INPUT min=4 max=200 step=1 value=24 label="LENGTH" title="FROM RING TO RING"
uniform float SPEED;    //$INPUT min=-10 max=10 step=0.1 value=4 label="SPEED" title="WITH LIVE OR FRAMES"
vec4 at(vec2 p) { // the pixel at p (in pixels), clear outside
    if (p.x < 0.0 || p.y < 0.0 || p.x >= uResolution.x || p.y >= uResolution.y) return vec4(0.0);
    return texture2D(uLayer, (floor(p) + 0.5) / uResolution);
}

void main() {
    vec2 m = CENTER * uResolution, p = gl_FragCoord.xy; float d = length(p - m);
    gl_FragColor = at(p + (d > 0.0 ? (p - m) / d : vec2(0.0)) * sin(d * 6.2832 / LENGTH - uTime * SPEED) * SIZE);
}
