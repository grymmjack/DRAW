// CHROMATIC - red and blue pulled apart
// DRAW starter shader. (c) 2026 grymmjack - MIT License
uniform float DISTANCE; //$INPUT min=0 max=16 step=1 value=2 label="DISTANCE" title="HOW FAR APART"
uniform float ANGLE;    //$INPUT min=0 max=360 step=5 value=0 label="ANGLE" title="WHICH WAY"
void main() {
    float a = radians(ANGLE); vec2 d = vec2(cos(a), sin(a)) * DISTANCE / uResolution;
    vec4 c = texture2D(uLayer, vUv), r = texture2D(uLayer, vUv - d), b = texture2D(uLayer, vUv + d); float al = max(c.a, max(r.a, b.a));
    gl_FragColor = al > 0.0 ? vec4(r.r * r.a / al, c.g * c.a / al, b.b * b.a / al, al) : vec4(0.0);
}
