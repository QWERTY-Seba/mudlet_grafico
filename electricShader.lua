return {
    shader = love.graphics.newShader([[
        extern float time;
        extern float intensity;

        vec4 effect(vec4 color, Image tex, vec2 tex_coords, vec2 screen_coords)
        {
            vec4 pixel = Texel(tex, tex_coords);
            float wave = sin(tex_coords.y * 50.0 + time * 20.0) * 0.2 * intensity;
            vec3 electrified = pixel.rgb + vec3(wave, wave*0.5, wave*0.8);
            return vec4(clamp(electrified, 0.0, 1.0), pixel.a);
        }
    ]]),
    defaults = {
        intensity = 1.0
    }
}
