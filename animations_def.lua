local animations = {}


animations.approach = {
    steps = {
        {"moveTo", actor="hero", target="enemy", duration=1.5},
        {"wait", duration=0.2},
        {"flash", actor="enemy", color={1,0,0}, duration=0.5},
        {"emitEffect", actor="enemy", effectType="sparkle"},
    }
}

animations.taunt = {
    steps = {
        {"text", value="You dare challenge me?!", duration=1.5},
    }
}

animations.doubleFlash = {
    steps = {
        {"flash", actor="hero", color={1,1,0}, duration=0.3},
        {"wait", duration=0.2},
        {"flash", actor="hero", color={0,1,1}, duration=0.3},
    }
}

animations.raiseWeapon = {
    steps = {
        {"attach", actor="hero", weapon="sword"},
        {"translate", actor="hero", duration=1, startOffsetY=0, endOffsetY=-30, offsetX=0},
        {"detach", actor="hero"}
    }
}


animations.slash = {
    steps = {
        {"moveTo", actor="hero", target="enemy", duration=0.4, offset=1, angle=-90},
        {"attach", actor="hero", weapon="sword"},
        {"swingWeapon", actor="hero", duration=0.8, startAngle=-90, endAngle=90, radius=20},
        {"pushBack", actor="hero", target="enemy", push=0.5, duration=0.3},
        {"applyShader", shaderName= "flashShader", actor="enemy", duration=1},
        {"detach", actor="hero"}
    }
}


animations.flashAttack = {
    steps = {
        
        {"attach", actor="hero", weapon="sword"},
        {"translate", actor="hero", duration=0.5, startOffsetY=0, endOffsetY=-30, offsetX=0},
        {"emitEffect", actor="hero", effectType="flashRombo", duration=2},
        {"detach", actor="hero"}
    }
}

animations.heal = {
    steps = {
        {"emitEffect", actor="hero", effectType="heal", duration=2},
        
    }
}

animations.burn = {
    steps = {
        {"emitEffect", actor="enemy", effectType="burn", duration=2}
        
    }
}

animations.drain = {
    steps = {
        {"emitEffect",target="hero", actor="enemy", flow=true, effectType="drain", duration=2}
        
    }
}

animations.rayo = {
    steps = {
        {"emitEffect",target="enemy", actor="hero", effectType="rayo", duration=0.8}
        
    }
}

animations.aura = {
    steps = {
        {"emitEffect", actor="hero", effectType="sparkle", duration=2},
    }
}

animations.salto = {
    steps = {
        {"jump", actor="hero", x = 0, y = 0, h = 0, jumpH = 8 , duration=1},
    }
}
animations.shake = {
    steps = {
        {"shake", actor="hero"},
    }
}

animations.chains = {
    steps = {
        {"emitEffect", actor="hero", target="enemy", effectType = "chains", duration = 2},
    }
}

animations.squash = {
    steps = {
        {"applyShader", actor="hero", shaderName="squashShader", duration = 1},
    }
}

animations.test = {
    steps = {
        {"emitEffect", actor="hero", target="enemy", effectType = "chains", duration = 2},
        {"shake", actor="enemy", duration=0.5, intensity = 0.5},
        {"moveTo", actor="enemy", target="hero", duration=1, offset=1, angle=-90},
        {"applyShader", actor="hero", shaderName="squashShader", duration = 0.5},
        {"emitEffect", actor="enemy", effectType = "burn_smoke", duration = 1.5, async=true, followActor=true},
        {"jump", actor="enemy", x = 0, y = 0, h = 0, jumpH = 8 , duration=1},
    }
}
animations.mostrar_texto = {
    steps = {
        {"show_message", text = "Cono", actor = "hero",  async=true}, 
        --{"textAboveHead", text = "WAWAWA", actor = "enemy", duration=5}
        
    }
}   




-- animations.effects["rayoDeSinceridad"] = {
--     steps = {
--         {"attach", actor="hero", weapon="staff"},
--         {"translate", actor="hero", duration=1, startOffsetY=0, endOffsetY=-30},
--         {"emitEffect", actor="enemy", effectType="lightningBeam", duration=1.5},
--         {"detach", actor="hero"}
--     }
-- }

-- animations.effects["chuparEnergia"] = {
--     steps = {
--         {"attach", actor="hero", weapon="staff"},
--         {"emitEffect", actor="enemy", effectType="drainEnergy", duration=2},
--         {"detach", actor="hero"}
--     }
-- }

-- animations.effects["buenAura"] = {
--     steps = {
--         {"emitEffect", actor="hero", effectType="goodAura", duration=3},
--     }
-- }

-- animations.effects["marcaSiniestra"] = {
--     steps = {
--         {"emitEffect", actor="enemy", effectType="sinisterMark", duration=3},
--     }
-- }


-- animations.effects["debilitar"] = {
--     steps = {{"emitEffect", actor="enemy", effectType="weaken", duration=2}}
-- }

-- animations.effects["piromancia"] = {
--     steps = {
--         {"attach", actor="hero", weapon="staff"},
--         {"emitEffect", actor="enemy", effectType="fireSpell", duration=2},
--         {"detach", actor="hero"}
--     }
-- }

-- animations.effects["cancelacion"] = {
--     steps = {{"emitEffect", actor="enemy", effectType="cancel", duration=1.5}} 
-- }

-- animations.effects["curarDebilitar"] = {
--     steps = {
--         {"emitEffect", actor="hero", effectType="healWeakened", duration=2}
--     }
-- }

-- animations.effects["sanar"] = {
--     steps = {{"emitEffect", actor="hero", effectType="heal", duration=2}}
-- }

-- animations.effects["rayoDeCorrupcion"] = {
--     steps = {{"emitEffect", actor="enemy", effectType="corruptionBeam", duration=2}} 
-- }

-- animations.effects["luzDivina"] = {
--     steps = {{"emitEffect", actor="hero", effectType="divineLight", duration=3}} 
-- }

-- animations.effects["curarDeslumbrar"] = {
--     steps = {
--         {"emitEffect", actor="hero", effectType="healDazzle", duration=2}
--     }
-- }



-- animations.effects["absorberAlma"] = {
--     steps = {{"emitEffect", actor="enemy", effectType="soulAbsorb", duration=2}} 
-- }

-- animations.effects["paralizar"] = {
--     steps = {{"emitEffect", actor="enemy", effectType="paralyze", duration=2}}
-- }
return animations
