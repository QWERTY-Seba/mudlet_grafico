local renderer = require("modules.renderer")
local sprites = require("modules.sprites") -- gestor de sprites/primitivas

local entities = {list={}}

-- ------------------------
-- Gestión de entidades
-- ------------------------

--COMO AGREGAR ILUMINACION
function entities.add(data)
    --CAMBIAR EL NOMBRE
    local e = {
        id = data.id or ("entity_"..#entities.list+1),
        type = data.type or "generic",

        -- Transformación
        x = data.x or 0,
        y = data.y or 0,
        h = data.h or 0,
        rotation = data.rotation or 0,
        scaleX = data.scaleX or 1,
        scaleY = data.scaleY or 1,
        flipX = data.flipX or false,
        flipY = data.flipY or false,
        zIndex = data.zIndex or 0,
        visible = (data.visible ~= false),

        -- Sprites
        spriteName = data.spriteName or "circle",
        forced_sprite = nil,
        frame = 1, --FRAME ACTUAL DE LA SECUENCIA
        timer = 0,
        animated = data.animated or false,
        frameRate = data.frameRate or 0.15,
        loop = true,

        -- Visual
        tint = {1,1,1,1},
        alpha = 1,
        --shaders = {},
        effects = {},

        -- Partículas y jerarquía
        pss = {},
        childs = {},
        parent = nil,
        mountPoint = nil,

        -- Estado lógico mínimo
        state = "idle",
        inventory = {},
        weapon = nil,

        -- Debug
        debug = false,
        bb = nil,
    }
    
    table.insert(entities.list, e)
end

function entities.get(id)
    for _,e in ipairs(entities.list) do
        if e.id == id then return e end
    end
end

function entities.update(dt)
    for _,e in ipairs(entities.list) do
        e.timer = e.timer + dt

        -- Animación base (solo si es animado)
        if e.animated then
            if e.timer > (e.frameRate or 0.15) then
                e.frame = e.frame + 1
                e.timer = 0

                -- if e.frame > sprites.countFrames(e.spriteName) then
                --     if e.loop then
                --         e.frame = 1
                --     else
                --         e.frame = sprites.countFrames(e.spriteName)
                --         e.state = "idle"
                --     end
                -- end
            end
        end

        -- Actualizar efectos dinámicos
        for i = #e.effects, 1, -1 do
            local fx = e.effects[i]
            if fx.update then fx:update(dt, e) end
            fx.timer = (fx.timer or 0) + dt
            if fx.duration and fx.timer >= fx.duration then
                table.remove(e.effects, i)
            end
        end

        -- Actualizar partículas
        for i = #e.pss, 1, -1 do
            local ps = e.pss[i]
            ps:update(dt)
            if ps.dead then
                table.remove(e.pss, i)
            end
        end

        -- Actualizar hijos
        for _,child in ipairs(e.childs) do
            child.x = e.x + (child.offsetX or 0)
            child.y = e.y + (child.offsetY or 0)
            child.h = e.h + (child.offsetH or 0)
        end
    end
end


-- ------------------------
-- Draw pasivo y dinámico
-- ------------------------
function entities.draw()
    for _,e in ipairs(entities.list) do
        if e.visible then
            local isoX, isoY = renderer.iso(e.x, e.y, e.h)
            local sprite, image = sprites.getFrame(e.spriteName, 1 , e.frame) --OCUPAR FILA 0 POR AHORA, CAMBIAR A VARIANTE

            love.graphics.push()
            love.graphics.translate(isoX, isoY)

            -- Acumuladores
            local scaleX, scaleY = e.scaleX, e.scaleY
            local rotation = e.rotation
            local tint = {e.tint[1], e.tint[2], e.tint[3], (e.tint[4] or 1) * (e.alpha or 1)}
            local activeShaders = {}

            -- Efectos
            for _,fx in ipairs(e.effects) do
                if fx.active then
                    if fx.type == "shader" and fx.shader then
                        table.insert(activeShaders, fx.shader)
                    elseif fx.type == "tint" and fx.color then
                        tint = fx.color
                    elseif fx.type == "scale" then
                        scaleX, scaleY = fx.x, fx.y
                    elseif fx.type == "rotate" then
                        rotation = fx.angle
                    end
                end
            end

            -- Aplicar shaders
            -- Buscar primer shader activo
            
            --PARECE QUE SOLO SE PUEDE TENER 1 SHADER ACTIVO A LA VEZ, HABRIA QUE BUSCAR COMO MEZCLARLOS            
            local activeShader, fxShaderData
            for _,fx in ipairs(e.effects) do
                if fx.active and fx.type == "shader" and fx.shader then
                    activeShader = fx.shader
                    fxShaderData = fx
                    break
                end
            end

            if activeShader and fxShaderData then
                -- Enviar todos los params que haya
                if fxShaderData.params then
                    for k,v in pairs(fxShaderData.params) do
                        activeShader:send(k, v)
                    end
                end
            
                -- Si el shader usa "time", lo calculamos siempre
                if activeShader:hasUniform("time") and fxShaderData.startTime then
                    activeShader:send("time", love.timer.getTime() - fxShaderData.startTime)
                end
            
                love.graphics.setShader(activeShader)
            end

            
            

            -- Aplicar color
            love.graphics.setColor(tint)

            -- Dibujar sprite o primitiva
            if type(sprite) == "function" then
                sprite(e.params or {})
            elseif sprite then
                love.graphics.draw(
                    image,
                    sprite.quad,
                    0, -sprite.h,
                    rotation,
                    (e.flipX and -scaleX or scaleX),
                    (e.flipY and -scaleY or scaleY),
                    sprite.w/2, 0
                )
            end

            -- Dibujar partículas (encima o debajo según quieras)
            for _,ps in ipairs(e.pss) do
                love.graphics.draw(ps, 0, 0)
            end

            -- Reset
            love.graphics.setShader()
            love.graphics.setColor(1,1,1,1)
            love.graphics.pop()

            -- Dibujar hijos
            for _,child in ipairs(e.childs) do
                entities.drawSingle(child)
            end

            -- Debug opcional
            if e.debug then
                love.graphics.setColor(0,1,0,0.8)
                love.graphics.rectangle("line", isoX-16, isoY-32, 32, 32)
            end
        end
    end
end

return entities
