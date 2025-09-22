return {
    shader = love.graphics.newShader([[
        extern float floatY; // 0.0 = sin efecto, 1.0 = mitad borrada

        vec4 effect(vec4 color, Image tex, vec2 tex_coords, vec2 screen_coords)
        {
            // cuántas franjas mantener (1.0 = normal, 0.5 = solo la mitad de las filas)
            float scale = 1.0 - floatY;
        
            // convertir Y a una “rejilla” discreta
            float steps = 1.0 / scale;          // ej: scale=0.5 → steps=2
            float newY = floor(tex_coords.y * steps) / steps;
        
            // clamp por seguridad
            newY = clamp(newY, 0.0, 1.0);
        
            return Texel(tex, vec2(tex_coords.x, newY)) * color;
        }
        
        
]]), 
    defaults = {
        
        floatY = 0 -- elimina 25% arriba/abajo para simular compresión vertical
    }
}