// STARFIELD - stars that come at you
// DRAW starter shader. (c) 2026 grymmjack - MIT License
//$ANTIALIAS OFF
uniform vec2 CENTER;    //$INPUT value=0.5,0.5 label="CENTER" title="ITS MIDDLE"
uniform float SPEED;    //$INPUT min=-5 max=5 step=0.1 value=1 label="SPEED" title="WITH LIVE OR FRAMES"
uniform int AMOUNT;     //$INPUT min=1 max=12 value=6 label="AMOUNT" title="HOW MANY"
uniform float SIZE;     //$INPUT min=1 max=4 step=0.5 value=1.5 label="SIZE" title="THE NEAR ONES"
uniform vec3 COLOR;     //$INPUT value=#FFFFFF label="COLOR"
uniform bool CLEAR;     //$INPUT value=0 label="CLEAR" title="ONLY THE STARS, NO BLACK"
float hash(vec2 p) { p = fract(p * vec2(0.1031, 0.1030)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x); }

void main() {
    vec2 m = CENTER * uResolution; float l = 0.0;
    for (int i = 0; i < AMOUNT; i++) {
        float z = fract(float(i) / float(AMOUNT) - uTime * SPEED * 0.12), k = 0.15 + z * 3.0; vec2 q = (gl_FragCoord.xy - m) / uResolution.y * k * 8.0, c = floor(q);
        vec2 s = c + vec2(hash(c + float(i) * 17.0), hash(c + float(i) * 31.0 + 5.0)) * 0.8 + 0.1; vec2 d = abs(floor(gl_FragCoord.xy) - floor(m + s * uResolution.y / (k * 8.0)));
        if (hash(c + float(i) * 7.0) > 0.55 && max(d.x, d.y) < max(1.0, SIZE * (1.0 - z))) l = max(l, (1.0 - z) * min(1.0, z * 12.0));
    }
    gl_FragColor = CLEAR ? vec4(COLOR, l) : vec4(COLOR * l, 1.0);
}
