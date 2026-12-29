// MIRROR - one half onto the other
// DRAW starter shader. (c) 2026 grymmjack - MIT License
//$ANTIALIAS OFF
uniform int WAY;        //$INPUT choices="LEFT TO RIGHT,RIGHT TO LEFT,TOP TO BOTTOM,BOTTOM TO TOP,FOUR WAYS" value=0 label="WAY" title="WHICH HALF IS KEPT"
uniform float WHERE;    //$INPUT min=0 max=1 step=0.01 value=0.5 label="WHERE" title="WHERE THE MIRROR IS"
vec4 at(vec2 p) { // the pixel at p (in pixels), clear outside
    if (p.x < 0.0 || p.y < 0.0 || p.x >= uResolution.x || p.y >= uResolution.y) return vec4(0.0);
    return texture2D(uLayer, (floor(p) + 0.5) / uResolution);
}

void main() {
    vec2 p = gl_FragCoord.xy; float x = floor(WHERE * uResolution.x), y = floor(WHERE * uResolution.y);
    if ((WAY == 0 || WAY == 4) && p.x > x) p.x = 2.0 * x - p.x; if (WAY == 1 && p.x < x) p.x = 2.0 * x - p.x;
    if ((WAY == 2 || WAY == 4) && p.y < y) p.y = 2.0 * y - p.y; if (WAY == 3 && p.y > y) p.y = 2.0 * y - p.y;
    gl_FragColor = at(p);
}
