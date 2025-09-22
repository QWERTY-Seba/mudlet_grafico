local renderer = require("modules.renderer")
local terrain = {tiles={}}

function terrain.init(radius)
    terrain.tiles = {}
    for x=-radius,radius do
        for y=-radius,radius do
            if x*x + y*y <= radius*radius then
                table.insert(terrain.tiles, {x=x, y=y, h=0})
            end
        end
    end
end

function terrain.draw()

    love.graphics.setColor(0.3, 0.8, 0.3)
    for _,tile in ipairs(terrain.tiles) do
        local isoX, isoY = renderer.iso(tile.x, tile.y, tile.h)

        -- dibuja el tile
        local w, h = renderer.tileW / 2, renderer.tileH / 2
        love.graphics.polygon("fill",
            isoX, isoY,
            isoX + w, isoY + h,
            isoX, isoY + 2*h,
            isoX - w, isoY + h
        )

        -- texto con coordenadas
        local text = string.format("(%d,%d)", tile.x, tile.y)
        love.graphics.setColor(1, 1, 1) -- blanco para el texto
        love.graphics.print(text, isoX - 10, isoY + 8) -- posición centrada aprox
        love.graphics.setColor(0.3, 0.8, 0.3) -- restaurar color para siguientes tiles
    end
end

return terrain
