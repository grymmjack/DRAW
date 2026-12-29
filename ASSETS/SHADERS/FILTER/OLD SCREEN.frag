// OLD SCREEN - one phosphor color and dither, like an old computer
// DRAW starter shader. (c) 2026 grymmjack - MIT License
//$ANTIALIAS OFF
uniform int SCREEN;     //$INPUT choices="GREEN,AMBER,WHITE,GAME BOY" value=0 label="SCREEN" title="WHICH ONE"
uniform float LINES;    //$INPUT min=0 max=100 step=1 value=30 label="LINES" title="HOW DARK EVERY OTHER LINE IS"
float bayer(vec2 p) { // 4 x 4 ordered dither, 0 - 1
    p = mod(floor(p), 4.0); vec2 h = floor(p / 2.0), l = mod(p, 2.0);
    float a = l.x * 2.0 + l.y * 3.0 - l.x * l.y * 4.0, b = h.x * 2.0 + h.y * 3.0 - h.x * h.y * 4.0;
    return (a * 4.0 + b + 0.5) / 16.0;
}

void main() {
    vec4 c = texture2D(uLayer, vUv); float l = dot(c.rgb, vec3(0.30, 0.59, 0.11)); vec3 o;
    if (SCREEN == 3) {
        float s = floor(l * 3.0 + bayer(gl_FragCoord.xy)); o = s < 1.0 ? vec3(0.059, 0.220, 0.059) : s < 2.0 ? vec3(0.188, 0.384, 0.188) : s < 3.0 ? vec3(0.545, 0.675, 0.059) : vec3(0.608, 0.737, 0.059);
    } else o = (SCREEN == 0 ? vec3(0.25, 1.0, 0.35) : SCREEN == 1 ? vec3(1.0, 0.69, 0.1) : vec3(0.9, 0.95, 1.0)) * (floor(l * 3.0 + bayer(gl_FragCoord.xy)) / 3.0 * 0.92 + 0.05);
    if (SCREEN < 3 && mod(floor(gl_FragCoord.y), 2.0) < 1.0) o *= 1.0 - LINES / 100.0;
    gl_FragColor = vec4(o, c.a);
}
