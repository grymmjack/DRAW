// FILM - grain, wear and movement of a film print
// DRAW starter shader. (c) 2026 grymmjack - MIT License
//$ANTIALIAS OFF
uniform float GRAIN;     //$INPUT min=0 max=100 step=1 value=35 label="GRAIN" title="HOW MUCH GRAIN"
uniform float SIZE;      //$INPUT min=1 max=8 step=0.1 value=1.6 label="GRAIN SIZE" title="HOW BIG A CLUMP IS, IN PIXELS"
uniform float COLORGR;   //$INPUT min=0 max=100 step=1 value=35 label="COLOR GRAIN" title="0: GRAY GRAIN, 100: EVERY COLOR LAYER HAS ITS OWN"
uniform float WASHOUT;   //$INPUT min=0 max=100 step=1 value=20 label="WASHOUT" title="FADED: BLACKS LIFT, COLORS GO"
uniform vec3  TINT;      //$INPUT value=#FFE2B8 label="TINT" title="THE COLOR THE PRINT HAS TURNED"
uniform float TINTAMT;   //$INPUT min=0 max=100 step=1 value=30 label="TINT AMOUNT" title="HOW FAR IT HAS TURNED"
uniform float FLICKER;   //$INPUT min=0 max=100 step=1 value=15 label="FLICKER" title="THE LAMP CHANGES FROM FRAME TO FRAME"
uniform float JITTER;    //$INPUT min=0 max=20 step=0.1 value=1 label="JITTER" title="THE FRAME MOVES A LITTLE IN THE GATE, IN PIXELS"
uniform float JUMPS;     //$INPUT min=0 max=100 step=1 value=5 label="JUMPS" title="HOW OFTEN THE FILM SLIPS"
uniform float WARP;      //$INPUT min=0 max=30 step=0.1 value=0 label="WARP" title="THE FILM IS NOT FLAT, IN PIXELS"
uniform float OFFSET;    //$INPUT min=0 max=10 step=0.1 value=0.5 label="COLOR OFFSET" title="RED AND BLUE BESIDE EACH OTHER, IN PIXELS"
uniform float DUST;      //$INPUT min=0 max=100 step=1 value=20 label="DUST" title="SPECKS, NEW ONES EVERY FRAME"
uniform float HAIRS;     //$INPUT min=0 max=100 step=1 value=8 label="HAIRS" title="HAIRS THAT STAY A FEW FRAMES"
uniform float SCRATCHES; //$INPUT min=0 max=100 step=1 value=12 label="SCRATCHES" title="LINES DOWN THE FILM"
uniform float RATE;      //$INPUT min=1 max=30 step=1 value=18 label="FILM RATE" title="FILM FRAMES A SECOND"
uniform float SEED;      //$INPUT min=0 max=999 step=1 value=1 label="SEED" title="OTHER DUST, OTHER JUMPS"
uniform bool PALONLY;    //$INPUT value=0 label="STAY IN PALETTE" title="EVERY RESULT IS THE PALETTE'S NEAREST COLOR: FOR PIXEL ART"

float h1(float n) { n = fract(n * 0.1031); n *= n + 33.33; n *= n + n; return fract(n); }
float h2(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) { // smooth noise, 0 - 1
    vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
    return mix(mix(h2(i), h2(i + vec2(1.0, 0.0)), f.x), mix(h2(i + vec2(0.0, 1.0)), h2(i + 1.0), f.x), f.y);
}
float n1(float x) { float i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f); return mix(h1(i), h1(i + 1.0), f) - 0.5; }
float grain(vec2 p, float s) { // clumps of two sizes on top of single crystals: near a bell curve
    vec2 o = vec2(h1(s) * 511.0, h1(s + 7.0) * 511.0);
    float a = vn(p / SIZE + o), b = vn(p * 1.93 / SIZE + o.yx + 31.0), c = h2(floor(p / max(1.0, SIZE * 0.5)) + o + 77.0);
    return (a + b * 0.8 + c * 0.45) / 2.25 - 0.5;
}

vec3 nearest(vec3 c) { // the palette's color closest to c
    vec3 best = c; float d = 1e9;
    for (int i = 0; i < 256; i++) {
        if (i >= uPaletteSize) break;
        vec3 q = texture2D(uPalette, vec2((float(i) + 0.5) / float(uPaletteSize), 0.5)).rgb, e = q - c;
        float m = dot(e * e, vec3(0.30, 0.59, 0.11)); if (m < d) { d = m; best = q; }
    }
    return best;
}

void main() {
    vec2 px = vUv * uResolution; float fr = floor(uTime * RATE + 0.01), s = SEED * 17.0 + fr;
    // where this pixel comes from: weave, jumps, a film that is not flat
    vec2 mv = vec2(n1(fr * 0.45 + SEED), n1(fr * 0.6 + SEED + 90.0) * 1.4 + (h1(s + 3.0) - 0.5) * 0.5) * JITTER * 2.0;
    if (h1(s + 11.0) < JUMPS / 250.0) mv.y += (h1(s + 12.0) - 0.35) * uResolution.y * 0.12 * (0.3 + JUMPS / 100.0);
    vec2 wp = vec2(vn(vUv * vec2(1.5, 3.0) + vec2(SEED, uTime * 0.9)), vn(vUv * vec2(3.0, 1.5) + vec2(uTime * 0.7, SEED + 40.0))) - 0.5;
    vec2 at = px + mv + wp * WARP * 2.0;
    vec2 of = vec2(OFFSET, OFFSET * 0.35 * (1.0 + n1(fr * 0.3)));
    vec4 c = texture2D(uLayer, at / uResolution);
    vec4 cr = texture2D(uLayer, (at + of) / uResolution), cb = texture2D(uLayer, (at - of) / uResolution);
    if (cr.a > 0.0) c.r = cr.r; // (a clear pixel has no color to give)
    if (cb.a > 0.0) c.b = cb.b;
    // the print has faded
    float l = dot(c.rgb, vec3(0.30, 0.59, 0.11)), w = WASHOUT / 100.0;
    c.rgb = mix(c.rgb, mix(vec3(l), c.rgb, 0.45) * 0.58 + 0.33, w);
    c.rgb = mix(c.rgb, mix(vec3(l), c.rgb, 0.6) * TINT + TINT * 0.05, TINTAMT / 100.0);
    c.rgb *= 1.0 + (h1(s + 21.0) - 0.5 + n1(uTime * 2.0) * 0.8) * FLICKER / 140.0;
    // grain: strongest in the middle tones, weak in white and black
    l = clamp(dot(c.rgb, vec3(0.30, 0.59, 0.11)), 0.0, 1.0);
    float k = GRAIN / 100.0 * 1.1 * (0.16 + 3.2 * l * (1.0 - l)), g = grain(px, s);
    vec3 cg = vec3(grain(px, s + 301.0), grain(px, s + 602.0), grain(px, s + 903.0));
    c.rgb += mix(vec3(g), cg * vec3(1.0, 0.85, 1.35), COLORGR / 100.0) * k;
    // scratches: down the whole film, they wander and break
    for (int i = 0; i < 6; i++) {
        float n = float(i), life = floor((fr + n * 5.0) / (9.0 + n * 4.0)), r = h1(life * 7.0 + n * 91.0 + SEED);
        if (r < SCRATCHES / 110.0) {
            float x = h1(life + n * 13.0 + SEED * 3.0) * uResolution.x + n1(fr * 0.5 + n * 9.0) * 5.0 + (vn(vec2(n, vUv.y * 4.0 + fr)) - 0.5) * 1.5;
            float a = smoothstep(0.9 + r, 0.2, abs(px.x - x)) * smoothstep(0.25, 0.6, vn(vec2(n * 7.0 + life, vUv.y * 7.0 + fr * 0.7)));
            c.rgb = mix(c.rgb, h1(life + n) < 0.65 ? vec3(0.93, 0.95, 0.86) : vec3(0.06, 0.05, 0.04), a * 0.7);
        }
    }
    float u = uResolution.y / 240.0; // dust and hairs keep their size on the picture
    for (int i = 0; i < 14; i++) {
        float n = float(i), q = s * 3.0 + n * 57.0;
        if (h1(q) < DUST / 100.0 * 0.75) {
            vec2 d = px - vec2(h1(q + 1.0), h1(q + 2.0)) * uResolution; float r = (0.5 + pow(h1(q + 3.0), 4.0) * 4.0) * u;
            float e = length(d * vec2(1.0, 0.6 + h1(q + 5.0) * 0.8)) + (vn(d / u * 0.9 + q) - 0.5) * r * 1.5;
            c.rgb = mix(c.rgb, h1(q + 4.0) < 0.55 ? vec3(0.95, 0.94, 0.88) : vec3(0.05, 0.04, 0.03), smoothstep(r + 0.6, r - 0.4, e) * 0.88);
        }
    }
    for (int i = 0; i < 3; i++) {
        float n = float(i), life = floor((fr + n * 3.0) / (3.0 + n)), q = life * 5.0 + n * 77.0 + SEED;
        if (h1(q) < HAIRS / 110.0) {
            vec2 d = px - vec2(h1(q + 1.0), h1(q + 2.0)) * uResolution - vec2(h1(s) - 0.5, h1(s + 1.0) - 0.5) * 2.0;
            float R = (10.0 + h1(q + 3.0) * 26.0) * u, a0 = h1(q + 4.0) * 6.283; d -= R * vec2(cos(a0), sin(a0));
            float an = mod(atan(d.y, d.x) - a0 + 3.1416 + 9.4248, 6.2832) - 3.1416, len = 0.5 + h1(q + 5.0) * 1.1;
            float dist = abs(length(d) - R + sin(an * 5.0 + q) * R * 0.09);
            c.rgb = mix(c.rgb, vec3(0.05, 0.04, 0.03), smoothstep(0.55 * u + 0.5, 0.2 * u, dist) * smoothstep(len, len - 0.15, abs(an)) * 0.85);
        }
    }
    c.rgb = clamp(c.rgb, 0.0, 1.0); if (PALONLY) c.rgb = nearest(c.rgb);
    gl_FragColor = c;
}
