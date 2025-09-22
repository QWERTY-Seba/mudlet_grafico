-- animation_debug.lua
local animDefs = require("animations_def") -- tu archivo de definiciones
local animations = require("modules.animations")
local anim_debug = {}

anim_debug.buttons = {}
anim_debug.font = love.graphics.newFont(14)

-- Generar un botón por cada animación
function anim_debug.generateButtons()
    anim_debug.buttons = {}
    local x, y = 20, 20
    local w, h = 120, 30
    local spacing = 10
    local i = 1

    for name,_ in pairs(animDefs) do
        table.insert(anim_debug.buttons, {
            id = i,
            name = name,
            x = x,
            y = y + (h + spacing)*(i-1),
            w = w,
            h = h
        })
        i = i + 1
    end
end

-- Dibujar botones
function anim_debug.draw()
    love.graphics.setFont(anim_debug.font)
    for _,btn in ipairs(anim_debug.buttons) do
        love.graphics.setColor(0.2,0.2,0.2,0.9)
        love.graphics.rectangle("fill", btn.x, btn.y, btn.w, btn.h, 5,5)
        love.graphics.setColor(1,1,1,1)
        love.graphics.printf(btn.name, btn.x, btn.y+8, btn.w, "center")
    end
end

-- Detectar click
function anim_debug.mousepressed(mx, my, button)
    if button ~= 1 then return end
    for _,btn in ipairs(anim_debug.buttons) do
        if mx >= btn.x and mx <= btn.x+btn.w and my >= btn.y and my <= btn.y+btn.h then
            print("Ejecutar animación:", btn.name)
            animations.play(animDefs[btn.name] )
        end
    end
end

return anim_debug
