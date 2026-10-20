varying vec2 v_vTexcoord;
varying vec4 v_vColour;
void main() {
    float sprite_alpha = texture2D(gm_BaseTexture, v_vTexcoord).a;
    gl_FragColor = vec4(1.0, 0.92, 0.0, sprite_alpha * v_vColour.a);
}
