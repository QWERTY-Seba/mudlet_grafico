return {
    shader = love.graphics.newShader([[
        extern float amount; // positivo = estirar, negativo = achatar

        vec4 effect(vec4 color, Image tex, vec2 tex_coords, vec2 screen_coords)
        {
            float newY = tex_coords.y * (1.0 - amount) + 0.5 * amount;
            newY = clamp(newY, 0.0, 1.0);
            return Texel(tex, vec2(tex_coords.x, newY)) * color;
        }
    ]]),
    defaults = {
        amount = 0.2
    }
}
