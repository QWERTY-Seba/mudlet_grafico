return {
    shader = love.graphics.newShader([[
        extern vec3 glowColor;
        extern float glowWidth; // grosor máximo del resplandor

        vec4 effect(vec4 color, Image tex, vec2 tex_coords, vec2 screen_coords)
        {
            vec4 pixel = Texel(tex, tex_coords);
            vec4 finalColor = pixel;

            // Borde luminoso difuminado
            float edge = 0.0;
            for (int dx=-2; dx<=2; dx++) {
                for (int dy=-2; dy<=2; dy++) {
                    if (dx==0 && dy==0) continue;
                    vec2 offset = vec2(float(dx), float(dy)) * glowWidth / vec2(64.0,64.0);
                    vec4 n = Texel(tex, tex_coords + offset);
                    edge = max(edge, n.a);
                }
            }

            // Mezcla color del borde solo fuera del sprite
            if (pixel.a < 0.01 && edge > 0.0) {
                float fade = edge; // difuminado proporcional
                finalColor = vec4(glowColor * fade, fade);
            }

            return finalColor;
        }
    ]]),
    defaults = {
        glowColor = {0.4, 0.8, 1.0},
        glowWidth = 2.5,
    }
}
