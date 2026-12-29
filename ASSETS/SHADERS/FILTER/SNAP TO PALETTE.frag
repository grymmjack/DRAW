// SNAP TO PALETTE - only the palette's colors: put it on top of a stack
// DRAW starter shader. (c) 2026 grymmjack - MIT License
//$ANTIALIAS OFF
uniform float DITHER;   //$INPUT min=0 max=100 step=1 value=0 label="DITHER" title="MIXES COLORS THE PALETTE DOES NOT HAVE"
uniform bool HARD;      //$INPUT value=1 label="HARD EDGE" title="NO HALF CLEAR PIXELS"
float bayer(vec2 p) { // 4 x 4 ordered dither, 0 - 1
    p = mod(floor(p), 4.0); vec2 h = floor(p / 2.0), l = mod(p, 2.0);
    float a = l.x * 2.0 + l.y * 3.0 - l.x * l.y * 4.0, b = h.x * 2.0 + h.y * 3.0 - h.x * h.y * 4.0;
    return (a * 4.0 + b + 0.5) / 16.0;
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
    vec4 c = texture2D(uLayer, vUv); float b = bayer(gl_FragCoord.xy);
    if (HARD) c.a = c.a > (DITHER > 0.0 ? b : 0.5) ? 1.0 : 0.0;
    gl_FragColor = vec4(nearest(clamp(c.rgb + (b - 0.5) * 0.35 * DITHER / 100.0, 0.0, 1.0)), c.a);
}
