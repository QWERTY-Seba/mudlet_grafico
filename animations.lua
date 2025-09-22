local renderer = require("modules.renderer")
local characters = require("modules.entities")
local effects = require("modules.effects")
local sprites = require("modules.sprites")
local animations = {active = {}, actions = {}}
local shaders = require("modules.shaders")
local actions = animations.actions
local hud = require("modules.hud")
-- ------------------------
-- Acciones de personajes
-- ------------------------
--siempre retornar TRUE si hay problemas
--action.[nombre_funcion] = function(anim, step, dt)
    --validar presencia de parametros clave
    --inicilizar step.data o utilizar ya existente 
--end




-- modules/animations/actions.lua
-- modules/animations/actions.lua
actions.textAboveHead = function(anim, step, dt)
    local actor = characters.get(step.actor)
    if not actor or not step.text then return true end

    -- Inicializar
    step.timer = step.timer or 0
    step.duration = step.duration or 1
    step.started = true

    -- Guardamos los datos para dibujar en draw
    step._draw = function()
        if actor then
            local x = actor.x
            local y = actor.y 
            love.graphics.setColor(step.color or {1,1,1,1})
            love.graphics.printf(step.text, x - 50, y, 100, "center")
        end
    end

    -- Actualizamos timer
    step.timer = step.timer + dt

    -- Terminar cuando pase la duración
    return step.timer >= step.duration
end



actions.show_message = function(anim, step, dt)
    if not step.text or step.text == "" then
        print("show_message: step sin texto")
        return true
    end

    -- Buscar actor (puede ser nil si solo quieres texto)
    local actor = nil
    if step.actor then
        actor = characters.get(step.actor)
    end

    -- Pasar texto + id de actor (si existe) al HUD
    hud.showMessage(step.text, actor or nil)

    return true -- acción instantánea
end


--MOVER A COORDENADAS ABSOLUTAS 
actions.moveTo = function(anim, step, dt)
    local actor = characters.get(step.actor)
    local target = characters.get(step.target)
    if not actor or not target then return true end

    step.data = step.data or {}
    local data = step.data
    data.timer = data.timer or 0
    
    if not data.initialized then
        
        data.startX, data.startY = actor.x, actor.y

        local angle = step.angle or 0
        local offset = step.offset or 0
        local rad = math.rad(angle)
        data.destX = target.x + math.cos(rad) * offset
        data.destY = target.y + math.sin(rad) * offset

        data.initialized = true
    end

    data.timer = data.timer + dt
    local t = math.min(data.timer / (step.duration or 1), 1)

    actor.x = data.startX + (data.destX - data.startX) * t
    actor.y = data.startY + (data.destY - data.startY) * t

    if t >= 1 then
        actor.x = data.destX
        actor.y = data.destY
        return true
    end
end



actions.wait = function(anim, step, dt)
    anim.timer = anim.timer + dt
    return anim.timer >= (step.duration or 0.5)
end

actions.flash = function(anim, step, dt)
    local actor = characters.get(step.actor)
    if not actor then return true end

    anim.timer = anim.timer + dt
    local done = anim.timer >= (step.duration or 0.3)
    actor.flash = {color = step.color or {1,0,0}, active = not done}
    return done
end

actions.shake = function(anim, step, dt)
    local actor = characters.get(step.actor)
    if not actor then return true end

    step.data = step.data or {}
    local data = step.data
    data.timer = data.timer or 0

    if not data.initialized then
        -- Guardar posiciones base y configuración
        data.baseX = actor.x
        data.baseY = actor.y
        data.duration = step.duration or 0.5
        data.intensity = step.intensity or 1
        data.frequency = step.frequency or 5
        data.axis = step.axis or "screenX"
        data.initialized = true
    end

    -- Incrementar timer
    data.timer = data.timer + dt
    local t = math.min(data.timer / data.duration, 1)

    -- Cálculo del shake con decaimiento
    local decay = 1 - t
    local shake = math.sin(data.timer * data.frequency * math.pi * 2) * data.intensity * decay

    -- Aplicar offset según el eje
    local ox, oy = 0, 0
    if data.axis == "screenX" then ox = shake end
    if data.axis == "screenY" then oy = shake end

    actor.x = data.baseX + ox
    actor.y = data.baseY + oy

    -- Restaurar al terminar
    if data.timer >= data.duration then
        actor.x = data.baseX
        actor.y = data.baseY
        return true
    end

    return false
end




actions.emitEffect = function(anim, step, dt)
    local effects = require("modules.effects")
    local actor = characters.get(step.actor)
    local target = step.target and characters.get(step.target) or nil
    if not actor then return true end

    step.data = step.data or {}
    local data = step.data
    data.timer = data.timer or 0

    if not data.initialized then
        -- Posición inicial del actor
        local isoX, isoY = renderer.iso(actor.x, actor.y, actor.h or 0)
        data.effect = effects.add(step.effectType, {
            x = actor.x,
            y = actor.y,
            tx = target and renderer.iso(target.x, target.y, target.h or 0) or isoX,
            ty = target and renderer.iso(target.x, target.y, target.h or 0) or isoY,
            size = step.size,
            duration = step.duration or 0.5,
            ps = data.ps,                  -- si ya existe un ParticleSystem
            actorRef = actor,
            targetRef = target,
            followActor = step.followActor or false,
            followTarget = step.followTarget or false
        })

        -- Guardar flag de seguimiento
        

        data.initialized = true
    end

    -- Incrementar timer
    data.timer = data.timer + dt

    -- Actualizar posición si es necesario
    if data.effect.followActor then
        local isoX, isoY = renderer.iso(actor.x, actor.y, actor.h or 0)
        data.effect.x = actor.x
        data.effect.y = actor.y
    end

    if data.effect.followTarget and target then
        local isoX, isoY = renderer.iso(target.x, target.y, target.h or 0)
        data.effect.tx = target.x
        data.effect.ty = target.y
    end

    return data.timer >= (step.duration or 0.5)
end






actions.jump = function(anim, step, dt)
    local actor = characters.get(step.actor)
    if not actor then return true end

    step.data = step.data or {}
    local data = step.data

    if not data.initialized then
        data.timer = 0
        data.sx, data.sy, data.sh = actor.x, actor.y, actor.h or 0
        data.tx = step.x or actor.x
        data.ty = step.y or actor.y
        data.th = step.h or 0
        data.jumpH = step.jumpH or 32
        data.duration = step.duration or 1
        data.initialized = true
    end

    data.timer = data.timer + dt
    local t = math.min(data.timer / data.duration, 1)

    local nx = data.sx + (data.tx - data.sx) * t
    local ny = data.sy + (data.ty - data.sy) * t
    local nh = data.sh + (data.th - data.sh) * t

    local jumpOffset = data.jumpH * 4 * t * (1 - t)

    actor.x = nx
    actor.y = ny
    actor.h = nh + jumpOffset

    if data.timer >= data.duration then
        actor.h = data.th
        return true
    end

    return false
end




actions.attach = function(anim, step, dt)
    local actor = characters.get(step.actor)
    if not actor then return true end
    local weapon = actor.inventory[step.weapon]
    if weapon then
        actor.weapon = weapon
    end
    return true
end

actions.rotate = function(anim, step, dt)
    local actor = characters.get(step.actor)
    if not actor or not actor.weapon then return true end

    anim.timer = anim.timer + dt
    local t = math.min(anim.timer / (step.duration or 0.5), 1)

    local startAngle = math.rad(step.startAngle or -45)   -- grados a radianes
    local endAngle   = math.rad(step.endAngle or 45)
    local radius = step.radius or 15

    -- Barrido angular
    local angle = startAngle + (endAngle - startAngle) * t
    actor.weapon.offsetX = math.cos(angle) * radius
    actor.weapon.offsetY = math.sin(angle) * radius - 20  -- ajuste vertical para altura del personaje

    return t >= 1
end

--MOVER UNIDADES EN UNA DIRECCION
actions.translate = function(anim, step, dt)
    local actor = characters.get(step.actor)
    if not actor or not actor.weapon then return true end

    anim.timer = anim.timer + dt
    local t = math.min(anim.timer / (step.duration or 1), 1) -- Normalizamos tiempo

    -- Posición inicial (altura del pecho)
    if not anim.startOffsetY then
        anim.startOffsetY = step.startOffsetY or 0  -- altura inicial del arma
        anim.endOffsetY = step.endOffsetY or -30   -- altura final (arriba)
    end

    -- Lerp vertical del arma
    actor.weapon.offsetX = step.offsetX or 0
    actor.weapon.offsetY = anim.startOffsetY + (anim.endOffsetY - anim.startOffsetY) * t

    return t >= 1
end


actions.detach = function(anim, step, dt)
    local actor = characters.get(step.actor)
    if actor then actor.weapon = nil end
    return true
end

--AISLAR LOS SHADERS
-- shader dinámico de parpadeo


actions.pushBack = function(anim, step, dt)
    local actor = characters.get(step.actor)
    local target = characters.get(step.target)
    if not actor or not target then return true end

    anim.timer = anim.timer + dt

    -- Guardar posición inicial del target la primera vez
    anim.startPos = anim.startPos or {}
    if not anim.startPos[step.target] then
        anim.startPos[step.target] = {x = target.x, y = target.y, h = target.h}
    end

    local start = anim.startPos[step.target]
    local push = step.push or 0.5
    local dx = target.x - actor.x

    -- Mover target en la dirección opuesta
    if dx > 0 then
        target.x = start.x + push
    else
        target.x = start.x - push
    end

    -- Duración del empuje
    local duration = step.duration or 0.2
    if anim.timer >= duration then
        target.x = start.x
        target.y = start.y
        return true
    end
end

--ESTO TALVEZ DEBA APLICARSE DENTRO DE CHARACTERS?
-- Acción genérica para aplicar shaders a entidades
actions.applyShader = function(anim, step, dt)
    --validar existencia de parametros
    local actor = characters.get(step.actor)
    if not actor then return true end
    --inicializar data
    step.data = step.data or {}
    local data = step.data
    data.timer = data.timer or 0

    if not data.initialized then
        local shaderObj = shaders.get(step.shaderName)
        if not shaderObj then
            print("[Anim] Shader "..tostring(step.shaderName).." no encontrado")
            return true
        end

        -- Evitar duplicados
        for _,fx in ipairs(actor.effects) do
            if fx.type == "shader" and fx.shader == shaderObj then
                return true
            end
        end

        local params = {}
        if shaderObj.defaults then
            for k,v in pairs(shaderObj.defaults) do params[k] = v end
        end
        if step.params then
            for k,v in pairs(step.params) do params[k] = v end
        end

        table.insert(actor.effects, {
            type     = "shader",
            shader   = shaderObj.shader,
            active   = true,
            startTime= love.timer.getTime(),
            duration = step.duration or params.duration or 1,
            params   = params
        })

        data.initialized = true
    end
    --validar duracion o condicion de fin
    data.timer = data.timer + dt
    return data.timer >= (step.duration or 1)
end

--CAMBIAR Y ASEGURARSE DE QUE LAS FUNCIONES NO MODIFIQUEN ALGUNO DE LOS 3 PARAMETROS IMPORTANTES
local function deepcopy(tbl)
    if type(tbl) ~= "table" then return tbl end
    local copy = {}
    for k, v in pairs(tbl) do
        copy[k] = deepcopy(v)
    end
    return copy
end


-- ------------------------
-- Motor de animaciones
-- ------------------------
function animations.play(def)
    table.insert(animations.active, {
        steps = deepcopy(def.steps),
        index = 1,
        timer = 0,
        effectCreated = false,  -- reinicia flag
        started = false
    })
end




--SE ESTA MODICANDO STEPS, LO QUE CAUSA MODIFICACIONES GLOBALES
function animations.update(dt)
    for i = #animations.active, 1, -1 do
        print("anim " .. tostring(i))
        local anim = animations.active[i]
        local step = anim.steps[anim.index]

        if step then
            local actionName = step[1] or step.action
            local fn = animations.actions[actionName]

            if fn then
                anim.startPos = anim.startPos or {}

                if step.actor and not anim.startPos[step.actor] then
                    local a = characters.get(step.actor)
                    if a then
                        anim.startPos[step.actor] = {x=a.x, y=a.y, h=a.h}
                    end
                end

                if step.target and not anim.startPos[step.target] then
                    local t = characters.get(step.target)
                    if t then
                        anim.startPos[step.target] = {x=t.x, y=t.y, h=t.h}
                    end
                end

                -- Ejecutar la acción
                local finished = fn(anim, step, dt)
                finished = finished or false

                -- Avanzar el índice la primera vez si es async
                if step.async and not step.started then
                    anim.index = anim.index + 1
                    step.started = true
                elseif finished then
                    anim.index = anim.index + 1
                    anim.effectCreated = false
                end
            else
                anim.index = anim.index + 1
            end
        else
            
            if anim.startPos then
                for id, pos in pairs(anim.startPos) do
                    local c = characters.get(id)
                    if c then
                        c.x = pos.x
                        c.y = pos.y
                        c.h = pos.h
                    end
                end
            end

            table.remove(animations.active, i)
        end
    end
end






function animations.draw() end

return animations
