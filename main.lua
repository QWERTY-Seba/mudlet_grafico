local terrain = require("modules.terrain")
local renderer = require("modules.renderer")
local entities = require("modules.entities") --MODIFICAR PARA EMPEZAR A TRABAJAR CON ENTIDADES
local effects = require("modules.effects")
local animations = require("modules.animations")
local animDefs = require("animations_def")
local sprites = require("modules.sprites")
local anim_debug = require("modules.animation_debug")
local shaders = require("modules.shaders")
local shaders_debug = require("modules.shaders_debug")
local hud = require("modules.hud")


function love.load()
    shaders.update() -- CARGAR SHADERS DESDE EL DISCO
    
    

    love.window.setTitle("MUD Visual Interface - Demo")
    love.window.setMode(900, 700, {resizable=false})

    terrain.init(8)
    
    entities.add({id="hero", spriteName="3x6_caballeroMontado", x=-3, y=3, h=0, color={0.2,0.6,1}})
    entities.add({id="enemy",spriteName="3x6_caballeroMontado", x=0, y=0, h=0, color={1,0.3,0.3}, flipX=true})
    renderer.load_fondo("bosque", "assets/forest.png", 8, 500, 300, -240, "blur")
    
    
    --DEBUG
    anim_debug.generateButtons()
    shaders_debug.generateButtons()
    --effects.add("flashRombo", {x=0, y=0, duration=2})
end

function love.update(dt)
    shaders.update()
    entities.update(dt)
    animations.update(dt)
    effects.update(dt)
    hud.update(dt)
end
function love.conf(t)
    t.console = true
end
function love.draw()
    renderer.begin()
    renderer.render_fondo("bosque")
    terrain.draw()
    --renderer.drawArena(380)
    entities.draw()
    animations.draw()
    love.graphics.setColor(1,1,1,1)
    effects.draw()
    
    renderer.finish()

    love.graphics.setColor(1,1,1)
    love.graphics.print("[SPACE] Slash Attack", 10, 10)
    love.graphics.print("TileH (perspectiva): " .. tostring(renderer.tileH), 10, 30)
    
    hud.draw()
    --DEBUG
    anim_debug.draw()
    shaders_debug.draw()

end

function love.mousepressed(x, y, button)
    anim_debug.mousepressed(x, y, button)
    shaders_debug.mousepressed(x, y, button)

end

function love.keypressed(key)
    
    if key == "space" then
        animations.play(animDefs.slash)
    end

    if key == "1" then
        animations.play(animDefs.raiseWeapon)
    end

    if key == "2" then
        animations.play(animDefs.flashAttack )
    end

    
    if key == "3" then
        animations.play(animDefs.heal )
    end
    
    if key == "4" then
        animations.play(animDefs.burn )
    end
    if key == "5" then
        animations.play(animDefs.drain )
    end

    if key == "6" then
        animations.play(animDefs.rayo )
    end
    if key == "7" then
        animations.play(animDefs.aura )
    end
    if key == "8" then
        animations.play(animDefs.salto )
    end
    if key == "9" then
        animations.play(animDefs.shake )
    end
    if key == "0" then
        animations.play(animDefs.chains )
    end
end

function love.wheelmoved(x, y)
    if y > 0 then
        renderer.tileH = renderer.tileH + 2 -- rueda arriba = más alto (ángulo más plano)
    elseif y < 0 then
        renderer.tileH = math.max(4, renderer.tileH - 2) -- rueda abajo = más bajo (ángulo más empinado)
    end
end