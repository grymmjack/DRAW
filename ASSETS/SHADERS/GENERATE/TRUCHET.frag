// TRUCHET - a maze of quarter circles
// DRAW starter shader. (c) 2026 grymmjack - MIT License
uniform float SIZE;     //$INPUT min=4 max=80 step=1 value=16 label="SIZE" title="HOW BIG A TILE IS"
uniform float WIDTH;    //$INPUT min=1 max=30 step=1 value=4 label="WIDTH" title="HOW WIDE THE LINE IS"
uniform int LOOK;       //$INPUT choices="CURVES,DIAGONALS" value=0 label="LOOK"
uniform vec3 LINE;      //$INPUT value=#F0C040 label="LINE"
uniform vec3 BACK;      //$INPUT value=#302060 label="BACK"
uniform int SEED;       //$INPUT min=0 max=999 value=1 label="SEED" title="ANOTHER ONE"
float hash(vec2 p) { p = fract(p * vec2(0.1031, 0.1030)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x); }

void main() {
    vec2 q = gl_FragCoord.xy / SIZE, c = floor(q), f = fract(q); if (hash(c + float(SEED)) > 0.5) f.x = 1.0 - f.x;
    float w = WIDTH / SIZE * 0.5, d = LOOK == 1 ? min(abs(f.x - f.y), min(abs(f.x - f.y - 1.0), abs(f.x - f.y + 1.0))) * 0.707 : min(abs(length(f) - 0.5), abs(length(f - 1.0) - 0.5));
    gl_FragColor = vec4(d < w ? LINE : BACK, 1.0);
}
