; EPIC QUEST: THE STAR REALMS - A Full-Featured RPG in STAR Language

use "modules/utils.st" as utils
use "modules/characters.st" as chars
use "modules/items.st" as items
use "modules/enemies.st" as enemies
use "modules/rooms.st" as rooms
use "modules/quests.st" as quests
use "modules/save_load.st" as save_load
use text as text
use random as random
use time as time
use console as console

remember game_running as true
remember player as null
remember all_rooms as {}
remember current_room_name as "start"
remember all_quests as {}
remember game_turn as 0
remember exits as []
remember exit_list as ""
remember player_action as ""
remember enemy_list as []
remember combat_result as {}
remember completed as []
remember escape_chance as 0
remember direction as ""
remember found_exit as false
remember active_quests as []
remember saved as {}
remember healed as 0
remember room_obj as {}
remember living_enemies as []

create action show_message(text as "")
    add text to message_log
    show text
end

create action clear_screen()
    repeat 10 times
        show ""
    end
end

create action show_separator()
    show "================================================"
end

create action pause_game()
    show ""
    show "Press Enter to continue..."
    do console.ask("")
end

create action show_header()
    do clear_screen()
    do show_separator()
    show "     EPIC QUEST: THE STAR REALMS"
    show "     A STAR Language Adventure RPG"
    do show_separator()
    show ""
end

create action create_character()
    do clear_screen()
    do show_separator()
    show "CHARACTER CREATION"
    do show_separator()
    show ""
    show "Choose your class:"
    show "  1. Warrior  - High health, strong attack, good defense"
    show "  2. Mage     - Low health, weak attack, powerful magic"
    show "  3. Rogue    - Balanced stats, high speed, critical hits"
    show ""

    remember choice as console.ask("Enter your choice (1-3): ")
    remember char_class as "warrior"

    if choice is equal to "1"
        set char_class to "warrior"
    otherwise
        if choice is equal to "2"
            set char_class to "mage"
        otherwise
            if choice is equal to "3"
                set char_class to "rogue"
            otherwise
                show "Invalid choice. Defaulting to Warrior."
                set char_class to "warrior"
            end
        end
    end

    show ""
    remember name as console.ask("Enter your hero's name: ")
    if text.length(name) is equal to 0
        set name to "Hero"
    end

    show ""
    show "Creating ${name} the ${char_class}..."
    do pause_game()

    return chars.create_player(name, char_class)
end

create action initialize_game()
    set all_rooms to rooms.create_all_rooms()
    set all_quests to quests.create_all_quests()

    do quests.start_quest(all_quests, player, "goblin_slayer")
    do quests.start_quest(all_quests, player, "crystal_collector")
    do quests.start_quest(all_quests, player, "ancient_key")
    do quests.start_quest(all_quests, player, "dragon_slayer")

    show ""
    show "Welcome to the Star Realms, " + player.name + "!"
    show "Your adventure begins in the Village Square."
    do pause_game()
end

create action main_game_loop()
    repeat while game_running is equal to true
        change game_turn by 1

        do show_separator()
        show chars.get_player_status(player)
        show ""
        show rooms.get_room_description(all_rooms, current_room_name)
        show ""

        do rooms.mark_visited(all_rooms, current_room_name)

        set exits to rooms.get_exits(all_rooms, current_room_name)
        show "Exits: "
        set exit_list to ""
        repeat for each exit_name in exits
            change exit_list to exit_list + exit_name + " "
        end
        show exit_list
        show ""

        set room_obj to rooms.get_room(all_rooms, current_room_name)
        set living_enemies to []
        repeat for each enemy in room_obj.enemies
            if enemies.is_enemy_defeated(enemy) is equal to false
                add enemy to living_enemies
            end
        end
        if text.length(living_enemies) is greater than 0
            show ""
            show "ENCOUNTER! Enemies present:"
            repeat for each enemy in living_enemies
                show "  - " + enemies.get_enemy_status(enemy)
            end
            show ""
            show "What will you do?"
            show "  1. Fight"
            show "  2. Flee (try to escape)"
            show "  3. Use potion"
            show ""

            set player_action to console.ask("Choose action (1-3): ")

            if player_action is equal to "1"
                set enemy_list to room_obj.enemies
                set combat_result to chars.run_combat(player, enemy_list)
                set player to combat_result.player

                if combat_result.won is equal to true
                    show ""
                    show "Victory! You defeated all enemies!"
                    repeat for each enemy in enemy_list
                        if enemies.is_enemy_defeated(enemy) is equal to true
                            change player.gold by enemy.gold_value
                            show "Found ${enemy.gold_value} gold on ${enemy.name}."
                        end
                    end
                    do rooms.mark_cleared(all_rooms, current_room_name)
                    set completed to quests.check_quest_completion(all_quests, player, player.enemies_defeated)
                    repeat for each quest_result in completed
                        show "QUEST COMPLETED: ${quest_result.title}!"
                        show "  Reward: ${quest_result.exp} EXP, ${quest_result.gold} gold"
                    end
                otherwise
                    show ""
                    show "You have been defeated! Game Over."
                    set game_running to false
                end
                do pause_game()
            otherwise
                if player_action is equal to "2"
                    set escape_chance to random.integer(1, 100)
                    if escape_chance is less than or equal to 50
                        show "You successfully escaped!"
                        do pause_game()
                    otherwise
                        show "Escape failed! You are caught in combat!"
                        set enemy_list to room_obj.enemies
                        set combat_result to chars.run_combat(player, enemy_list)
                        set player to combat_result.player
                        if combat_result.won is equal to false
                            set game_running to false
                        end
                        do pause_game()
                    end
                otherwise
                    if player_action is equal to "3"
                        if chars.has_item(player, "minor health potion") is equal to true
                            change player.potions by -1
                            do chars.heal_player(player, 25)
                            show "You drink a minor health potion and restore 25 HP!"
                        otherwise
                            if chars.has_item(player, "health potion") is equal to true
                                change player.potions by -1
                                do chars.heal_player(player, 50)
                                show "You drink a health potion and restore 50 HP!"
                            otherwise
                                show "You have no potions!"
                            end
                        end
                        do pause_game()
                    end
                end
            end
        otherwise
            show "What will you do?"
            show "  1. Move to another area"
            show "  2. Check inventory"
            show "  3. Check quests"
            show "  4. Save game"
            show "  5. Load game"
            show "  6. Rest (heal 20 HP)"
            show "  7. Quit game"
            show ""

            set player_action to console.ask("Choose action (1-7): ")

            if player_action is equal to "1"
                show "Available exits: "
                repeat for each exit_name in exits
                    show "  - " + exit_name
                end
                show ""
                set direction to console.ask("Enter direction: ")
                set found_exit to false
                repeat for each exit_name in exits
                    if exit_name is equal to direction
                        set found_exit to true
                    end
                end
                if found_exit is equal to true
                    set current_room_name to room_obj.exits[direction]
                    show "You travel to " + current_room_name + "."
                otherwise
                    show "You cannot go that way!"
                end
                do pause_game()
            otherwise
                if player_action is equal to "2"
                    show ""
                    show "INVENTORY"
                    do show_separator()
                    show "Gold: ${player.gold}"
                    show "Potions: ${player.potions}"
                    show "Equipped Weapon: " + player.equipped_weapon
                    show "Equipped Armor: " + player.equipped_armor
                    show ""
                    if text.length(player.inventory) is equal to 0
                        show "Your inventory is empty."
                    otherwise
                        repeat for each item in player.inventory
                            show "  - " + items.get_item_description(item)
                        end
                    end
                    show ""
                    do pause_game()
                otherwise
                    if player_action is equal to "3"
                        show ""
                        show "ACTIVE QUESTS"
                        do show_separator()
                        set active_quests to quests.get_active_quests(all_quests, player)
                        if text.length(active_quests) is equal to 0
                            show "No active quests."
                        otherwise
                            repeat for each q in active_quests
                                show "  - " + q.title
                                show "    " + q.objective
                                show ""
                            end
                        end
                        show "COMPLETED QUESTS: ${text.length(player.completed_quests)}"
                        show ""
                        do pause_game()
                    otherwise
                        if player_action is equal to "4"
                            do save_load.save_game_slot(player, all_rooms, all_quests, 1)
                            show "Game saved successfully!"
                            do pause_game()
                        otherwise
                            if player_action is equal to "5"
                                set saved to save_load.load_game_slot(1)
                                if text.length(saved) is greater than 0
                                    set player to saved.player
                                    set all_rooms to saved.rooms
                                    set all_quests to saved.quests
                                    set current_room_name to "start"
                                    show "Game loaded successfully!"
                                otherwise
                                    show "No save file found!"
                                end
                                do pause_game()
                            otherwise
                                if player_action is equal to "6"
                                    set healed to chars.heal_player(player, 20)
                                    show "You rest and recover ${healed} HP."
                                    do pause_game()
                                otherwise
                                    if player_action is equal to "7"
                                        show "Thanks for playing Epic Quest: The Star Realms!"
                                        set game_running to false
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
end

create action run_game()
    do show_header()
    show "Welcome to Epic Quest: The Star Realms!"
    show ""
    show "1. New Game"
    show "2. Load Game"
    show ""

    remember start_choice as console.ask("Select option (1-2): ")

    if start_choice is equal to "1"
        set player to create_character()
        do initialize_game()
    otherwise
        if start_choice is equal to "2"
            remember saved as save_load.load_game_slot(1)
            if text.length(saved) is greater than 0
                set player to saved.player
                set all_rooms to saved.rooms
                set all_quests to saved.quests
                set current_room_name to "start"
                show "Game loaded successfully!"
                do pause_game()
            otherwise
                show "No save file found! Starting new game..."
                set player to create_character()
                do initialize_game()
                do pause_game()
            end
        otherwise
            show "Invalid choice. Starting new game..."
            set player to create_character()
            do initialize_game()
            do pause_game()
        end
    end

    do main_game_loop()
end

do run_game()