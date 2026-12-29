// GLITCH - torn lines and shifted color
// DRAW starter shader. (c) 2026 grymmjack - MIT License
//$ANTIALIAS OFF
uniform float AMOUNT;   //$INPUT min=0 max=64 step=1 value=12 label="AMOUNT" title="HOW FAR LINES JUMP"
uniform float SHARE;    //$INPUT min=0 max=100 step=1 value=25 label="SHARE" title="HOW MANY OF THEM"
uniform float HEIGHT;   //$INPUT min=1 max=32 step=1 value=5 label="HEIGHT" title="HOW TALL A TEAR IS"
uniform float SPEED;    //$INPUT min=0 max=30 step=1 value=8 label="SPEED" title="CHANGES A SECOND"
uniform int SEED;       //$INPUT min=0 max=999 value=1 label="SEED" title="ANOTHER ONE"
vec4 at(vec2 p) { // the pixel at p (in pixels), clear outside
    if (p.x < 0.0 || p.y < 0.0 || p.x >= uResolution.x || p.y >= uResolution.y) return vec4(0.0);
    return texture2D(uLayer, (floor(p) + 0.5) / uResolution);
}
float hash(vec2 p) { p = fract(p * vec2(0.1031, 0.1030)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x); }

void main() {
    vec2 p = gl_FragCoord.xy; float t = floor(uTime * SPEED) + float(SEED) * 7.0, l = floor(p.y / HEIGHT), o = 0.0;
    if (hash(vec2(l, t)) < SHARE / 100.0) o = floor((hash(vec2(l + 91.0, t)) * 2.0 - 1.0) * AMOUNT);
    vec4 c = at(p + vec2(o, 0.0)); float k = o * 0.35;
    vec4 r = at(p + vec2(o + k, 0.0)), b = at(p + vec2(o - k, 0.0)); float al = max(c.a, max(r.a, b.a));
    gl_FragColor = al > 0.0 ? vec4(r.r * r.a / al, c.g * c.a / al, b.b * b.a / al, al) : vec4(0.0);
}
