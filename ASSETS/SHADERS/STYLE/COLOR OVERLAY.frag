// COLOR OVERLAY - the layer in one color
// DRAW starter shader. (c) 2026 grymmjack - MIT License
//$ANTIALIAS OFF
uniform vec3 COLOR;     //$INPUT value=#FF4060 label="COLOR" title="THE COLOR"
void main() { gl_FragColor = vec4(COLOR, texture2D(uLayer, vUv).a); }
