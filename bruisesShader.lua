return {
    shader = love.graphics.newShader([[
        extern int numMarks;       // cantidad de marcas
        extern float markWidth;    // grosor en % del sprite
        extern vec3 markColor;     // color rojo

        float rand(float x, float y) {
            return fract(sin(dot(vec2(x,y), vec2(12.9898,78.233))) * 43758.5453);
        }

        vec4 effect(vec4 color, Image tex, vec2 tex_coords, vec2 screen_coords)
        {
            vec4 pixel = Texel(tex, tex_coords);
            vec4 finalColor = pixel;

            for (int i = 0; i < numMarks; i++) {
                float seed = float(i);
                float yPos = rand(seed, 0.0); // posición vertical
                float xPos = rand(seed, 1.0); // posición horizontal

                // línea horizontal
                if (abs(tex_coords.y - yPos) < markWidth) {
                    finalColor.rgb = markColor;
                    finalColor.a = 1.0;
                }

                // línea diagonal opcional
                if (abs(tex_coords.y - tex_coords.x - yPos) < markWidth) {
                    finalColor.rgb = markColor;
                    finalColor.a = 1.0;
                }
            }

            return finalColor;
        }
    ]]),
    defaults = {
        numMarks  = 5,
        markWidth = 0.005,
        markColor = {0.8, 0.0, 0.0}
    }
}
