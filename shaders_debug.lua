local shaders    = require("modules.shaders")
local animations = require("modules.animations")

local shader_debug = {}

shader_debug.buttons = {}
shader_debug.font = love.graphics.newFont(14)

-- Generar un botón por cada shader cargado
function shader_debug.generateButtons()
    shader_debug.buttons = {}
    local w, h = 160, 30
    local spacing = 10

    -- Lado derecho de la pantalla
    local screenW = love.graphics.getWidth()
    local x = screenW - w - 20
    local y = 20
    local i = 1

    for name,_ in pairs(shaders.list) do
        table.insert(shader_debug.buttons, {
            id   = i,
            name = name,
            x    = x,
            y    = y + (h + spacing) * (i - 1),
            w    = w,
            h    = h
        })
        i = i + 1
    end
end

-- Dibujar botones
function shader_debug.draw()
    love.graphics.setFont(shader_debug.font)
    for _,btn in ipairs(shader_debug.buttons) do
        love.graphics.setColor(0.2, 0.2, 0.2, 0.9)
        love.graphics.rectangle("fill", btn.x, btn.y, btn.w, btn.h, 5, 5)
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.printf(btn.name, btn.x, btn.y + 8, btn.w, "center")
    end
end

-- Detectar click
function shader_debug.mousepressed(mx, my, button)
    if button ~= 1 then return end
    for _,btn in ipairs(shader_debug.buttons) do
        if mx >= btn.x and mx <= btn.x + btn.w and my >= btn.y and my <= btn.y + btn.h then
            print("Ejecutar shader:", btn.name)
            animations.play({
                steps = {
                    {"applyShader", actor="hero", shaderName=btn.name, duration=1}
                }
            })
        end
    end
end

return shader_debug
