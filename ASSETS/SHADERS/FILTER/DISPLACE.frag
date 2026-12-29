// DISPLACE - another layer pushes the pixels about
// DRAW starter shader. (c) 2026 grymmjack - MIT License
uniform sampler2D MAP;  //$INPUT label="BY" title="THE LAYER THAT DOES IT: RED ACROSS, GREEN UP, MIDDLE GREY NOWHERE"
uniform float ACROSS;   //$INPUT min=-64 max=64 step=1 value=10 label="ACROSS" title="HOW FAR SIDEWAYS"
uniform float UP;       //$INPUT min=-64 max=64 step=1 value=10 label="UP" title="HOW FAR UP OR DOWN"
vec4 at(vec2 p) { // the pixel at p (in pixels), clear outside
    if (p.x < 0.0 || p.y < 0.0 || p.x >= uResolution.x || p.y >= uResolution.y) return vec4(0.0);
    return texture2D(uLayer, (floor(p) + 0.5) / uResolution);
}

void main() {
    vec4 m = texture2D(MAP, vUv); vec2 o = (m.rg - 0.5) * 2.0 * m.a * vec2(ACROSS, UP);
    gl_FragColor = at(gl_FragCoord.xy - (DRAW_AA == 1 ? o : floor(o + 0.5)));
}
