// VIGNETTE - darker towards the corners
// DRAW starter shader. (c) 2026 grymmjack - MIT License
uniform vec2 CENTER;    //$INPUT value=0.5,0.5 label="CENTER" title="ITS MIDDLE"
uniform float SIZE;     //$INPUT min=0 max=150 step=1 value=60 label="SIZE" title="WHERE IT BEGINS"
uniform float SOFT;     //$INPUT min=1 max=150 step=1 value=60 label="SOFT" title="HOW SLOWLY IT COMES"
uniform vec3 COLOR;     //$INPUT value=#000000 label="COLOR" title="ITS COLOR"
uniform float BANDS;    //$INPUT min=0 max=16 step=1 value=0 label="BANDS" title="STEPS, 0 IS SMOOTH"
void main() {
    vec4 c = texture2D(uLayer, vUv); float d = clamp((length((vUv - CENTER) * 2.0) - SIZE / 100.0) / (SOFT / 100.0), 0.0, 1.0);
    if (BANDS > 0.5) d = floor(d * BANDS + 0.5) / BANDS;
    gl_FragColor = vec4(mix(c.rgb, COLOR, d), c.a);
}
