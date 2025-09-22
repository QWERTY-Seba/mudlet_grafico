return {
    shader = love.graphics.newShader([[
        extern vec3 fillColor;     // tinte del interior del sprite
        extern vec3 borderColor;   // color del borde
        extern float borderWidth;  // grosor del borde en pixeles
        extern float fillStrength; // intensidad del tinte interno

        vec4 effect(vec4 color, Image tex, vec2 tex_coords, vec2 screen_coords)
        {
            vec4 pixel = Texel(tex, tex_coords);

            // --- Color interno ---
            float gray = (pixel.r + pixel.g + pixel.b) / 3.0;
            vec3 tinted = mix(pixel.rgb, fillColor * gray, fillStrength);

            // --- Borde ---
            float maxAlpha = 0.0;
            int samples = 0;

            // muestreo vecinos para suavizar borde
            for (int dx=-1; dx<=1; dx++) {
                for (int dy=-1; dy<=1; dy++) {
                    if (dx == 0 && dy == 0) continue;
                    vec2 offset = vec2(float(dx), float(dy)) * borderWidth / vec2(64.0, 64.0);
                    vec4 neighbor = Texel(tex, tex_coords + offset);
                    maxAlpha = max(maxAlpha, neighbor.a);
                    samples++;
                }
            }

            // Si el pixel es transparente y tiene vecinos opacos → borde
            if (pixel.a < 0.01 && maxAlpha > 0.0) {
                return vec4(borderColor, 1.0);
            }

            // Pixel interno con tinte
            return vec4(tinted, pixel.a);
        }
    ]]),

    defaults = {
        fillColor    = {0.2,0.2,0.6}, -- azul hielo interno
        borderColor  = {0, 0, 1},  -- azul borde
        borderWidth  = 0.5,              -- grosor del borde
        fillStrength = 0.7,              -- intensidad del tinte
    }
}
