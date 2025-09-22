local hud = {}
local entities = require("modules.entities")
local sprites  = require("modules.sprites")

hud.activeMessage = nil

function hud.showMessage(text, actor)
    hud.activeMessage = {
        text = text,
        actor = actor or nil,
        x = 100,
        y = 400,
        w = 600,
        h = 150,
        bgColor = {0.7, 0.7, 0, 0.9},
        borderColor = {1, 1, 1, 1},
        textColor = {1, 1, 1, 1}
    }
end

function hud.update(dt) end

function hud.draw()
    if not hud.activeMessage then return end
    local msg = hud.activeMessage

    -- Fondo
    love.graphics.setColor(msg.bgColor)
    love.graphics.rectangle("fill", msg.x, msg.y, msg.w, msg.h, 8, 8)

    -- Borde
    love.graphics.setColor(msg.borderColor)
    love.graphics.setLineWidth(2)
    love.graphics.rectangle("line", msg.x, msg.y, msg.w, msg.h, 8, 8)

    local offset = 20

    -- Sprite del actor si existe
    if msg.actor then
        local sprite, image = sprites.getFrame(msg.actor.spriteName, 1, msg.actor.frame)
        local scaleX, scaleY = 1, 1

        if sprite and image then
            love.graphics.setColor(1,1,1,1)

            local spriteX = msg.x + 10
            local spriteY = msg.y

            if type(sprite) == "function" then
                love.graphics.push()
                love.graphics.translate(spriteX, spriteY)
                sprite(msg.actor.params or {})
                love.graphics.pop()
            else
                -- Recortar mitad superior del frame
                -- Recortar cuadrado de la mitad superior
-- Recortar cuadrado centrado horizontalmente de la mitad superior
local x, y, w, h = sprite.quad:getViewport()
local halfH = math.floor(h / 2)

-- Definir tamaño del cuadrado
local size = math.min(w, halfH)

-- Calcular inicio X centrado horizontalmente
local startX = x + math.floor((w - size) / 2)
local startY = y  -- parte superior

local quad = love.graphics.newQuad(
    startX, startY,
    size, size,
    image:getDimensions()
)

-- Escala para llenar altura del recuadro
scaleY = msg.h / size
scaleX = scaleY  -- mantener proporción

love.graphics.draw(
    image,
    quad,
    spriteX, spriteY,
    0,
    scaleX, scaleY,
    0, 0  -- origen superior-izquierda
)

            end

            -- Ajustar offset para el texto
            offset = spriteX - msg.x + (sprite.w * scaleX) + 10
        end
    end

    -- Texto
    love.graphics.setColor(msg.textColor)
    love.graphics.printf(msg.text, msg.x + offset, msg.y + 10, msg.w - offset - 10, "left")
end





return hud
