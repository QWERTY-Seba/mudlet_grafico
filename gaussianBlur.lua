-- modules/gaussianBlur.lua
local blurShader = love.graphics.newShader([[
extern number radius;

vec4 effect(vec4 color, Image tex, vec2 tc, vec2 px) {
    vec4 sum = vec4(0.0);
    int samples = 5; // cantidad de muestras
    float weight[5] = float[](0.227027, 0.1945946, 0.1216216, 0.054054, 0.016216);
    
    for (int i = -4; i <= 4; i++) {
        sum += Texel(tex, tc + vec2(i*radius,0.0) * px) * weight[abs(i)];
    }
    return sum * color;
}
]])
blurShader:send("radius", 1) -- ajustar intensidad del blur
return blurShader
