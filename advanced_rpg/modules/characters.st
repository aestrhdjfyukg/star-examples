; CHARACTERS.MODULE - Player character and NPC management

use "utils.st" as utils

; Create a new player character
create action create_player(name as "Hero", char_class as "warrior")
    remember player as {
        name: name,
        class: char_class,
        level: 1,
        experience: 0,
        experience_to_next: 100,
        max_health: 100,
        health: 100,
        attack: 8,
        defense: 6,
        magic: 6,
        speed: 8,
        gold: 25,
        potions: 3,
        inventory: [],
        equipped_weapon: "rusty sword",
        equipped_armor: "cloth tunic",
        quest_flags: {active_quests: []},
        completed_quests: [],
        discovered_areas: [],
        total_damage_dealt: 0,
        total_damage_taken: 0,
        enemies_defeated: 0
    }

    if char_class is equal to "warrior"
        set player.max_health to 120
        set player.health to 120
        set player.attack to 12
        set player.defense to 8
        set player.magic to 4
        set player.speed to 6
    otherwise
        if char_class is equal to "mage"
            set player.max_health to 80
            set player.health to 80
            set player.attack to 6
            set player.defense to 4
            set player.magic to 14
            set player.speed to 8
        otherwise
            if char_class is equal to "rogue"
                set player.max_health to 100
                set player.health to 100
                set player.attack to 10
                set player.defense to 6
                set player.magic to 6
                set player.speed to 12
            end
        end
    end
    return player
end

; Get player's effective attack (includes weapon bonus)
create action get_effective_attack(player as {})
    remember base_attack as player.attack
    if player.equipped_weapon is equal to "rusty sword"
        change base_attack by 2
    otherwise
        if player.equipped_weapon is equal to "iron sword"
            change base_attack by 5
        otherwise
            if player.equipped_weapon is equal to "steel sword"
                change base_attack by 9
            otherwise
                if player.equipped_weapon is equal to "mage staff"
                    change base_attack by 3
                    change base_attack by player.magic div 2
                otherwise
                    if player.equipped_weapon is equal to "rogue daggers"
                        change base_attack by 4
                        change base_attack by player.speed div 3
                    end
                end
            end
        end
    end
    return base_attack
end

; Get player's effective defense (includes armor bonus)
create action get_effective_defense(player as {})
    remember base_defense as player.defense
    if player.equipped_armor is equal to "cloth tunic"
        change base_defense by 2
    otherwise
        if player.equipped_armor is equal to "leather armor"
            change base_defense by 5
        otherwise
            if player.equipped_armor is equal to "chain mail"
                change base_defense by 9
            otherwise
                if player.equipped_armor is equal to "plate armor"
                    change base_defense by 14
                end
            end
        end
    end
    return base_defense
end

; Format player status for display
create action get_player_status(player as {})
    return "${player.name} the ${player.class}  |  Level ${player.level}  |  HP ${player.health}/${player.max_health}  |  EXP ${player.experience}/${player.experience_to_next}  |  Gold ${player.gold}"
end

; Check if player has an item in inventory
create action has_item(player as {}, item_name as "")
    repeat for each item in player.inventory
        if item is equal to item_name
            return true
        end
    end
    return false
end

; Heal player by amount (capped at max health)
create action heal_player(player as {}, amount as 0)
    remember new_health as player.health + amount
    if new_health is greater than player.max_health
        set new_health to player.max_health
    end
    remember heal_amount as new_health - player.health
    change player.health by heal_amount
    return heal_amount
end

; Run turn-based combat between player and a list of enemies
create action run_combat(player as {}, enemy_list as [])
    remember round as 1
    remember player_attack as 0
    remember player_defense as 0
    remember all_defeated as false
    remember target as null
    remember enemy_attack as 0
    remember damage as 0
    repeat while true
        show ""
        show "--- Round ${round} ---"
        
        ; Player turn
        set player_attack to get_effective_attack(player)
        set player_defense to get_effective_defense(player)
        
        set all_defeated to true
        repeat for each enemy in enemy_list
            if enemy.health is greater than 0
                set all_defeated to false
            end
        end
        if all_defeated is equal to true
            return {won: true, player: player}
        end
        
        ; Find first living enemy
        set target to null
        repeat for each enemy in enemy_list
            if enemy.health is greater than 0
                set target to enemy
                stop repeating
            end
        end
        
        show ""
        show "You attack ${target.name} for ${player_attack} damage!"
        change target.health by -player_attack
        change player.total_damage_dealt by player_attack
        
        if target.health is less than or equal to 0
            show target.name + " has been defeated!"
            change player.enemies_defeated by 1
        end
        
        ; Check if all enemies defeated
        set all_defeated to true
        repeat for each enemy in enemy_list
            if enemy.health is greater than 0
                set all_defeated to false
            end
        end
        if all_defeated is equal to true
            return {won: true, player: player}
        end
        
        ; Enemy turns
        repeat for each enemy in enemy_list
            if enemy.health is greater than 0
                set enemy_attack to enemy.attack
                set damage to enemy_attack - player_defense
                if damage is less than 1
                    set damage to 1
                end
                change player.health by -damage
                change player.total_damage_taken by damage
                show "${enemy.name} attacks you for ${damage} damage!"
                
                if player.health is less than or equal to 0
                    set player.health to 0
                    show "You have been defeated!"
                    return {won: false, player: player}
                end
            end
        end
        
        change round by 1
    end
end

; END OF CHARACTERS.MODULE