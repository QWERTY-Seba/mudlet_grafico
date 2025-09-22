return {
    shader = love.graphics.newShader([[
        extern vec3 flashColor;
        extern float time;
        extern float duration;
        extern float interval;

        vec4 effect(vec4 color, Image tex, vec2 tex_coords, vec2 screen_coords)
        {
            vec4 pixel = Texel(tex, tex_coords);

            if (pixel.a < 0.01) return pixel;
            if (time >= duration) return pixel;

            float phase = mod(time, interval * 2.0);
            if (phase < interval)
                return vec4(flashColor.rgb, pixel.a);
            else
                return pixel;
        }
    ]]),

    defaults = {
        flashColor = {1, 1, 1},
        duration   = 0.5,
        interval   = 0.1,
    }
}