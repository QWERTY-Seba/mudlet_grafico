return {
    shader = love.graphics.newShader([[
        extern int numDrops;      // cantidad de gotas/lineas
        extern float dropWidth;   // grosor horizontal en % del sprite
        extern vec3 dropColor;    // color rojo

        float rand(float x, float y) {
            return fract(sin(dot(vec2(x,y), vec2(12.9898,78.233))) * 43758.5453);
        }

        vec4 effect(vec4 color, Image tex, vec2 tex_coords, vec2 screen_coords)
        {
            vec4 pixel = Texel(tex, tex_coords);
            vec4 finalColor = pixel;

            for (int i = 0; i < numDrops; i++) {
                float seed = float(i);
                float dropX = rand(seed, 0.0); // posición horizontal aleatoria
                float dropYStart = rand(seed, 1.0); // posición vertical inicial
                float step = 0.1; // separación de segmentos

                // dibujar línea segmentada
                for (float y = dropYStart; y < 1.0; y += step) {
                    if (abs(tex_coords.x - dropX) < dropWidth && abs(tex_coords.y - y) < step/2.0) {
                        finalColor.rgb = dropColor;
                        finalColor.a = 1.0;
                    }
                }
            }

            return finalColor;
        }
    ]]),
    defaults = {
        numDrops  = 5,
        dropWidth = 0.5,
        dropColor = {1.0, 0.0, 0.0}
    }
}
