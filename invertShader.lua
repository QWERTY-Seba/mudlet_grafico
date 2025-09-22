return {
    shader = love.graphics.newShader([[
        vec4 effect(vec4 color, Image tex, vec2 tex_coords, vec2 screen_coords)
        {
            vec4 pixel = Texel(tex, tex_coords);
            return vec4(1.0 - pixel.rgb, pixel.a);
        }
    ]]),
    defaults = {}
}
