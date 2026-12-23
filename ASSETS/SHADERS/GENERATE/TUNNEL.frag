// TUNNEL - into a tunnel of tiles
// DRAW starter shader. (c) 2026 grymmjack - MIT License
uniform vec2 CENTER;    //$INPUT value=0.5,0.5 label="CENTER" title="ITS MIDDLE"
uniform int TILES;      //$INPUT min=2 max=32 value=12 label="TILES" title="ROUND THE TUNNEL"
uniform float SPEED;    //$INPUT min=-5 max=5 step=0.1 value=1 label="SPEED" title="WITH LIVE OR FRAMES"
uniform float TWIST;    //$INPUT min=-4 max=4 step=0.1 value=0.5 label="TWIST"
uniform vec3 COLOR1;    //$INPUT value=#20104A label="COLOR 1"
uniform vec3 COLOR2;    //$INPUT value=#F04080 label="COLOR 2"
void main() {
    vec2 p = (gl_FragCoord.xy - CENTER * uResolution) / uResolution.y; float r = max(0.001, length(p)), z = 0.35 / r, a = atan(p.y, p.x) / 6.2831853;
    float u = floor((a + z * TWIST * 0.1) * float(TILES)), v = floor(z * 4.0 + uTime * SPEED * 2.0), k = mod(u + v, 2.0);
    gl_FragColor = vec4(mix(COLOR1, COLOR2, k) * clamp(r * 3.2, 0.0, 1.0), 1.0);
}
