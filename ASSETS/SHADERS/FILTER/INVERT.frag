// INVERT - a negative
// DRAW starter shader. (c) 2026 grymmjack - MIT License
//$ANTIALIAS OFF
void main() { vec4 c = texture2D(uLayer, vUv); gl_FragColor = vec4(1.0 - c.rgb, c.a); }
