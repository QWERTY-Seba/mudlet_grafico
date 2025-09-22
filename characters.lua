
--MODIFICAR CODIGO A ALGO DINAMICO QUE CARGUE IMAGENES 


local renderer = require("modules.renderer")
local entities = {list={}}





-- Sprite sheet config
local spriteSheet = love.graphics.newImage("sprites/characters.png")
local frameWidth, frameHeight = 92, 99
local quads = {}

-- Para analizar píxeles necesitamos ImageData
local imageData = love.image.newImageData("sprites/characters.png")

-- toggle debug
local DEBUG = true

local function makeGreedyQuad(col, row)
    local startX = col * frameWidth
    local startY = row * frameHeight

    local minX, minY = frameWidth, frameHeight
    local maxX, maxY = 0, 0

    -- Buscar bounding box dentro de la celda
    for y = 0, frameHeight-1 do
        for x = 0, frameWidth-1 do
            local r,g,b,a = imageData:getPixel(startX+x, startY+y)
            if a > 0.05 then -- pixel visible (ajusta el umbral si es necesario)
                if x < minX then minX = x end
                if y < minY then minY = y end
                if x > maxX then maxX = x end
                if y > maxY then maxY = y end
            end
        end
    end

    -- Evitar valores inválidos si todo era transparente
    if maxX < minX or maxY < minY then
        minX, minY, maxX, maxY = 0,0, frameWidth-1, frameHeight-1
    end

    local q = love.graphics.newQuad(
        startX + minX, startY + minY,          -- origen recorte
        (maxX - minX + 1), (maxY - minY + 1),  -- ancho y alto ajustado
        spriteSheet:getDimensions()
    )

    return q, (maxX-minX+1), (maxY-minY+1), minX, minY
end

-- Crear quads de la segunda fila (fila=2 → índice row=1)
for col = 0, 5 do
    local quad, w, h, ox, oy = makeGreedyQuad(col, 1)
    quads[#quads+1] = {
        quad = quad,
        w = w, h = h,
        ox = ox, oy = oy
    }
end


-- Personajes
function entities.add(data)
    data.inventory = data.inventory or {} -- armas
    data.weapon = nil
    data.frame = 1         -- frame actual
    data.timer = 0         -- control de animación
    data.state = "idle"    -- idle, anim
    data.flipX = data.flipX or false -- nueva propiedad: invertir horizontal
    entities.list[#entities.list+1] = data
end

function entities.get(id)
    for _,c in ipairs(entities.list) do
        if c.id == id then return c end
    end
end

function entities.update(dt)
    for _,c in ipairs(entities.list) do
        c.timer = c.timer + dt

        -- Animación idle/aleatoria
        if c.state == "idle" and math.random() < 0.002 then
            c.state = "anim"
            c.frame = 1
            c.timer = 0
        end

        if c.state == "anim" then
            if c.timer > 0.15 then
                c.frame = c.frame + 1
                c.timer = 0
                if c.frame > #quads then
                    c.state = "idle"
                    c.frame = 1
                end
            end
        end
    end
end

function entities.draw()
    for _,e in ipairs(entities.list) do
        local isoX, isoY = renderer.iso(e.x, e.y, e.h)
        local sprite, image = sprites.get(e.spriteName, e.frame)

        love.graphics.push()
        love.graphics.translate(isoX, isoY)

        -- Aplicar escala/rotación si hay
        local scaleX, scaleY = 1, 1
        local rotation = 0
        local tint = {1,1,1,1}
        local activeShader = nil

        if e.effects then
            for _,fx in ipairs(e.effects) do
                if fx.active then
                    if fx.type == "shader" then
                        activeShader = fx.shader
                    elseif fx.type == "tint" then
                        tint = fx.color
                    elseif fx.type == "scale" then
                        scaleX, scaleY = fx.x, fx.y
                    elseif fx.type == "rotate" then
                        rotation = fx.angle
                    end
                end
            end
        end

        -- aplicar shader
        if activeShader then
            love.graphics.setShader(activeShader)
        end

        -- aplicar tint
        love.graphics.setColor(tint)

        if type(sprite) == "function" then
            -- Figura primitiva
            sprite(e.params or {})
        else
            -- Sprite
            love.graphics.draw(
                image,
                sprite.quad,
                0, -sprite.h,
                rotation,
                (e.flipX and -scaleX or scaleX), scaleY,
                sprite.w/2, 0
            )
        end

        -- reset
        love.graphics.setShader()
        love.graphics.setColor(1,1,1,1)
        love.graphics.pop()
    end
end



return entities
