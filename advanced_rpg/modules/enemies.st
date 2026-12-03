; ENEMIES.MODULE - Enemy definitions and encounter generation

use "utils.st" as utils
use "characters.st" as chars

; Create an enemy
create action create_enemy(name as "Goblin", level as 1, health as 30, attack as 5, defense as 2, magic as 1, speed as 6, experience as 15, gold as 5)
    remember enemy as {
        name: name,
        level: level,
        max_health: health,
        health: health,
        attack: attack,
        defense: defense,
        magic: magic,
        speed: speed,
        experience_value: experience,
        gold_value: gold,
        is_boss: false
    }
    return enemy
end

; Create a boss enemy
create action create_boss(name as "Boss", level as 10, health as 500, attack as 20, defense as 10, magic as 10, speed as 8, experience as 500, gold as 100)
    remember enemy as create_enemy(name, level, health, attack, defense, magic, speed, experience, gold)
    set enemy.is_boss to true
    return enemy
end

; Get all predefined enemies
create action get_all_enemies()
    remember enemies as []
    add create_enemy("Goblin", 1, 30, 5, 2, 1, 6, 15, 5) to enemies
    add create_enemy("Orc", 2, 60, 9, 4, 2, 5, 30, 12) to enemies
    add create_enemy("Skeleton", 2, 45, 7, 3, 3, 4, 25, 8) to enemies
    add create_enemy("Wolf", 1, 40, 8, 1, 1, 10, 20, 6) to enemies
    add create_enemy("Bandit", 3, 70, 11, 5, 2, 7, 40, 20) to enemies
    add create_enemy("Ogre", 5, 150, 15, 8, 3, 4, 100, 40) to enemies
    add create_enemy("Dark Mage", 4, 80, 6, 3, 12, 6, 80, 30) to enemies
    add create_enemy("Giant Spider", 3, 90, 10, 4, 2, 5, 60, 15) to enemies
    add create_boss("Dragon Lord", 15, 500, 25, 12, 15, 7, 500, 200) to enemies
    return enemies
end

; Find enemy by name
create action find_enemy_by_name(enemy_list as [], name as "")
    repeat for each enemy in enemy_list
        if enemy.name is equal to name
            return enemy
        end
    end
    return null
end

; Scale enemy stats by level multiplier
create action scale_enemy(enemy as {}, multiplier as 1.0)
    change enemy.max_health by enemy.max_health * multiplier - enemy.max_health
    set enemy.health to enemy.max_health
    change enemy.attack by enemy.attack * multiplier - enemy.attack
    change enemy.defense by enemy.defense * multiplier - enemy.defense
    change enemy.magic by enemy.magic * multiplier - enemy.magic
    change enemy.experience_value by enemy.experience_value * multiplier - enemy.experience_value
    change enemy.gold_value by enemy.gold_value * multiplier - enemy.gold_value
    return enemy
end

; Generate a random enemy based on player level
create action generate_random_enemy(player_level as 1)
    use random as r
    remember all_enemies as get_all_enemies()
    ; Pick a random enemy from the list
    remember idx as r.integer(0, text.length(all_enemies) - 1)
    remember base_enemy as all_enemies at idx
    ; Clone it
    remember enemy as {
        name: base_enemy.name,
        level: base_enemy.level,
        max_health: base_enemy.max_health,
        health: base_enemy.max_health,
        attack: base_enemy.attack,
        defense: base_enemy.defense,
        magic: base_enemy.magic,
        speed: base_enemy.speed,
        experience_value: base_enemy.experience_value,
        gold_value: base_enemy.gold_value,
        is_boss: base_enemy.is_boss
    }
    ; Scale based on player level
    remember scale as player_level
    if scale is less than 1
        set scale to 1
    end
    return scale_enemy(enemy, scale)
end

; Generate a random encounter
create action generate_encounter(player_level as 1)
    use random as r
    remember encounter_type as r.integer(1, 4)
    remember enemies as []
    if encounter_type is equal to 1
        ; Single enemy
        add generate_random_enemy(player_level) to enemies
    otherwise
        if encounter_type is equal to 2
            ; Two enemies
            add generate_random_enemy(player_level) to enemies
            add generate_random_enemy(player_level) to enemies
        otherwise
            if encounter_type is equal to 3
                ; Three enemies
                add generate_random_enemy(player_level) to enemies
                add generate_random_enemy(player_level) to enemies
                add generate_random_enemy(player_level) to enemies
            otherwise
                ; Boss encounter
                add create_boss("Ancient Dragon", player_level * 2, player_level * 50, player_level * 4, player_level * 2, player_level * 3, 6, player_level * 50, player_level * 20) to enemies
            end
        end
    end
    remember result as {
        enemies: enemies,
        type: encounter_type
    }
    return result
end

; Damage an enemy
create action damage_enemy(enemy as {}, amount as 0)
    remember final_damage as utils.reduce_damage(amount, enemy.defense)
    change enemy.health by -final_damage
    if enemy.health is less than 0
        set enemy.health to 0
    end
    return final_damage
end

; Check if enemy is defeated
create action is_enemy_defeated(enemy as {})
    if enemy.health is less than or equal to 0
        return true
    otherwise
        return false
    end
end

; Get enemy status summary
create action get_enemy_status(enemy as {})
    remember status as ""
    set status to "${enemy.name} (Level ${enemy.level})"
    set status to status + " | HP: ${enemy.health}/${enemy.max_health}"
    set status to status + " | ATK: ${enemy.attack} | DEF: ${enemy.defense}"
    if enemy.is_boss
        set status to status + " [BOSS]"
    end
    return status
end

; END OF ENEMIES.MODULE