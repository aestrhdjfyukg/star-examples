; QUESTS.MODULE - Quest system for tracking objectives and rewards

use "utils.st" as utils
use "items.st" as items
use "enemies.st" as enemies
use "characters.st" as chars

; Create a quest
create action create_quest(id as "", title as "", description as "", objective as "", reward_exp as 0, reward_gold as 0, reward_item as null, completed as false)
    remember quest as {
        id: id,
        title: title,
        description: description,
        objective: objective,
        reward_exp: reward_exp,
        reward_gold: reward_gold,
        reward_item: reward_item,
        completed: completed,
        started: false
    }
    return quest
end

; Helper: check if a key exists in a dictionary
create action dict_has_key(dict as {}, key as "")
    repeat for each dict_key in dict
        if dict_key is equal to key
            return true
        end
    end
    return false
end

; Create all predefined quests
create action create_all_quests()
    ; Goblin Slayer
    remember qs1 as create_quest("goblin_slayer", "Goblin Slayer", "Defeat 5 goblins in the Dark Forest.", "Defeat 5 goblins", 100, 50, null, false)

    ; Crystal Collector
    remember crystal_item as items.create_quest_item("crystal shard", 0, "A glowing shard")
    remember qs2 as create_quest("crystal_collector", "Crystal Collector", "Retrieve the crystal shard from the Deep Forest ruins.", "Find the crystal shard", 200, 100, crystal_item, false)

    ; Dragon Slayer
    remember tooth_item as items.create_quest_item("dragon tooth", 0, "A massive dragon tooth")
    remember qs3 as create_quest("dragon_slayer", "Dragon Slayer", "Defeat the Dragon Lord in the Dragon's Lair.", "Defeat the Dragon Lord", 500, 500, tooth_item, false)

    ; Ancient Key
    remember key_item as items.create_quest_item("ancient key", 0, "A rusted key")
    remember qs4 as create_quest("ancient_key", "The Ancient Key", "Find the ancient key hidden in the Deep Forest.", "Find the ancient key", 150, 75, key_item, false)

    remember quests as {
        goblin_slayer: qs1,
        crystal_collector: qs2,
        dragon_slayer: qs3,
        ancient_key: qs4
    }

    return quests
end

; Start a quest for the player
create action start_quest(quests as {}, player as {}, quest_id as "")
    if dict_has_key(quests, quest_id) is equal to true
        set quests[quest_id].started to true
        add quest_id to player.quest_flags["active_quests"]
        return true
    end
    return false
end

; Check if a quest is completed
create action is_quest_completed(player as {}, quest_id as "")
    repeat for each completed_id in player.completed_quests
        if completed_id is equal to quest_id
            return true
        end
    end
    return false
end

; Complete a quest and give rewards
create action complete_quest(quests as {}, player as {}, quest_id as "")
    if dict_has_key(quests, quest_id) is equal to false
        return null
    end
    remember quest as quests[quest_id]
    if quest.completed is equal to true
        return null
    end
    set quest.completed to true
    add quest_id to player.completed_quests
    do chars.gain_experience(player, quest.reward_exp)
    change player.gold by quest.reward_gold
    if quest.reward_item is not equal to null
        do chars.add_to_inventory(player, quest.reward_item)
    end
    remember result as {
        quest_id: quest_id,
        title: quest.title,
        exp: quest.reward_exp,
        gold: quest.reward_gold,
        item: quest.reward_item
    }
    return result
end

; Check if any active quests can be completed
create action check_quest_completion(quests as {}, player as {}, enemies_defeated as 0)
    remember newly_completed as []
    repeat for each quest_id in player.quest_flags["active_quests"]
        if dict_has_key(quests, quest_id) is equal to true
            remember quest as quests[quest_id]
            if quest.completed is equal to false
                if quest_id is equal to "goblin_slayer"
                    if player.enemies_defeated is greater than or equal to 5
                        add complete_quest(quests, player, quest_id) to newly_completed
                    end
                end
                if quest_id is equal to "crystal_collector"
                    if chars.has_item(player, "crystal shard") is equal to true
                        add complete_quest(quests, player, quest_id) to newly_completed
                    end
                end
                if quest_id is equal to "ancient_key"
                    if chars.has_item(player, "ancient key") is equal to true
                        add complete_quest(quests, player, quest_id) to newly_completed
                    end
                end
                if quest_id is equal to "dragon_slayer"
                    if dict_has_key(player.quest_flags, "dragon_defeated") is equal to true
                        if player.quest_flags["dragon_defeated"] is equal to true
                            add complete_quest(quests, player, quest_id) to newly_completed
                        end
                    end
                end
            end
        end
    end
    return newly_completed
end

; Get active quests for player
create action get_active_quests(quests as {}, player as {})
    remember active as []
    if dict_has_key(player.quest_flags, "active_quests") is equal to false
        return active
    end
    repeat for each quest_id in player.quest_flags["active_quests"]
        if dict_has_key(quests, quest_id) is equal to true
            add quests[quest_id] to active
        end
    end
    return active
end

; END OF QUESTS.MODULE