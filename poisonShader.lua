return {
    shader = love.graphics.newShader([[
        extern vec3 poisonColor; // morado
        extern float borderWidth;
        extern float intensity;  // fuerza del tinte
        extern float time;

        vec4 effect(vec4 color, Image tex, vec2 tex_coords, vec2 screen_coords)
        {
            // Movimiento suave tipo “flotante”
            vec2 coords = tex_coords;
            coords.x += sin(tex_coords.y * 10.0 + time*2.0) * 0.01;
            coords.y += cos(tex_coords.x * 10.0 + time*2.0) * 0.01;

            vec4 pixel = Texel(tex, coords);

            // Tinte morado
            vec3 tinted = mix(pixel.rgb, poisonColor, intensity);

            // Borde
            float maxAlpha = 0.0;
            for (int dx=-1; dx<=1; dx++) {
                for (int dy=-1; dy<=1; dy++) {
                    if (dx==0 && dy==0) continue;
                    vec2 offset = vec2(float(dx), float(dy)) * borderWidth / vec2(64.0,64.0);
                    vec4 n = Texel(tex, tex_coords + offset);
                    maxAlpha = max(maxAlpha, n.a);
                }
            }
            if (pixel.a < 0.01 && maxAlpha > 0.0) {
                return vec4(poisonColor, 1.0);
            }

            return vec4(tinted, pixel.a);
        }
    ]]),
    defaults = {
        poisonColor = {0.7, 0.3, 0.9}, -- morado
        borderWidth = 1.0,
        intensity   = 0.6,
    }
}
