// MASK - another layer says where it shows
// DRAW starter shader. (c) 2026 grymmjack - MIT License
//$ANTIALIAS OFF
uniform sampler2D MAP;  //$INPUT label="BY" title="THE LAYER THAT IS THE MASK"
uniform int BY;         //$INPUT choices="ITS SHAPE,ITS LIGHT" value=0 label="USE" title="WHERE IT IS OPAQUE, OR WHERE IT IS LIGHT"
uniform bool TURNED;    //$INPUT value=0 label="INVERT" title="WHERE IT IS NOT"
uniform int MAPSet;     // 1: a layer is picked
void main() {
    vec4 c = texture2D(uLayer, vUv), m = texture2D(MAP, vUv); float k = BY == 0 ? m.a : dot(m.rgb, vec3(0.30, 0.59, 0.11)) * m.a;
    gl_FragColor = MAPSet == 0 ? c : vec4(c.rgb, c.a * (TURNED ? 1.0 - k : k));
}
