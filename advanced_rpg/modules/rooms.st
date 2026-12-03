; ROOMS.MODULE - Room/location definitions and exploration

use "utils.st" as utils
use "enemies.st" as enemies
use "items.st" as items

; Create a room
create action create_room(name as "", description as "", enemies as [], items as [], exits as {}, visited as false)
    remember room as {
        name: name,
        description: description,
        enemies: enemies,
        items: items,
        exits: exits,
        visited: visited,
        cleared: false
    }
    return room
end

; Create all game rooms
create action create_all_rooms()
    ; Starting room
    remember start_enemies as []
    remember start_items as []
    remember start_exits as {"north": "forest", "east": "town_shop", "south": "tavern"}
    remember start_room as create_room("Village Square", "The heart of the starting village. A fountain bubbles in the center, and paths lead in all directions.", start_enemies, start_items, start_exits, false)

    ; Forest
    remember forest_enemies as [enemies.create_enemy("Goblin", 1, 30, 5, 2, 1, 6, 15, 5), enemies.create_enemy("Wolf", 1, 40, 8, 1, 1, 10, 20, 6)]
    remember forest_items as []
    remember forest_exits as {"south": "start", "east": "deep_forest"}
    remember forest_room as create_room("Dark Forest", "Tall trees block most of the sunlight. Strange noises echo from deeper in the woods.", forest_enemies, forest_items, forest_exits, false)

    ; Deep forest
    remember deep_forest_enemies as [enemies.create_enemy("Orc", 2, 60, 9, 4, 2, 5, 30, 12), enemies.create_enemy("Giant Spider", 3, 90, 10, 4, 2, 5, 60, 15)]
    remember deep_forest_items as [items.create_quest_item("ancient key", 0, "A rusted key from an ancient tomb")]
    remember deep_forest_exits as {"west": "forest", "north": "ruins"}
    remember deep_forest_room as create_room("Deep Forest", "The forest grows darker here. Ancient ruins are visible through the trees.", deep_forest_enemies, deep_forest_items, deep_forest_exits, false)

    ; Ruins
    remember ruins_enemies as [enemies.create_enemy("Skeleton", 2, 45, 7, 3, 3, 4, 25, 8), enemies.create_enemy("Dark Mage", 4, 80, 6, 3, 12, 6, 80, 30)]
    remember ruins_items as [items.create_quest_item("crystal shard", 0, "A glowing shard of unknown origin")]
    remember ruins_exits as {"south": "deep_forest", "east": "dragon_lair"}
    remember ruins_room as create_room("Ancient Ruins", "Crumbling stone structures covered in vines. A feeling of ancient power lingers here.", ruins_enemies, ruins_items, ruins_exits, false)

    ; Town shop
    remember shop_enemies as []
    remember shop_items as []
    remember shop_exits as {"west": "start"}
    remember shop_room as create_room("Town Shop", "A well-stocked shop with weapons, armor, and potions for sale.", shop_enemies, shop_items, shop_exits, false)

    ; Tavern
    remember tavern_enemies as []
    remember tavern_items as []
    remember tavern_exits as {"north": "start"}
    remember tavern_room as create_room("The Drunken Dragon Tavern", "A cozy tavern where adventurers gather to share tales and rest.", tavern_enemies, tavern_items, tavern_exits, false)

    ; Dragon lair
    remember dragon_enemies as [enemies.create_boss("Dragon Lord", 15, 500, 25, 12, 15, 7, 500, 200)]
    remember dragon_items as [items.create_quest_item("dragon tooth", 0, "A massive tooth from a fallen dragon")]
    remember dragon_exits as {"west": "ruins"}
    remember dragon_room as create_room("Dragon's Lair", "A massive cavern filled with gold and the bones of unfortunate adventurers. A dragon sleeps atop a pile of treasure.", dragon_enemies, dragon_items, dragon_exits, false)

    remember rooms as {
        start: start_room,
        forest: forest_room,
        deep_forest: deep_forest_room,
        ruins: ruins_room,
        town_shop: shop_room,
        tavern: tavern_room,
        dragon_lair: dragon_room
    }

    return rooms
end

create action get_room(rooms as {}, name as "")
    remember found as false
    repeat for each key in rooms
        if key is equal to name
            set found to true
        end
    end
    if found is equal to true
        return rooms[name]
    end
    return null
end

create action mark_visited(rooms as {}, name as "")
    remember found as false
    repeat for each key in rooms
        if key is equal to name
            set found to true
        end
    end
    if found is equal to true
        set rooms[name].visited to true
    end
end

create action mark_cleared(rooms as {}, name as "")
    remember found as false
    repeat for each key in rooms
        if key is equal to name
            set found to true
        end
    end
    if found is equal to true
        set rooms[name].cleared to true
    end
end

create action get_exits(rooms as {}, name as "")
    remember found as false
    repeat for each key in rooms
        if key is equal to name
            set found to true
        end
    end
    if found is equal to true
        remember room as rooms[name]
        remember exit_names as []
        repeat for each exit_name in room.exits
            add exit_name to exit_names
        end
        return exit_names
    end
    return []
end

create action get_room_description(rooms as {}, name as "")
    remember found as false
    repeat for each key in rooms
        if key is equal to name
            set found to true
        end
    end
    if found is equal to false
        return "Unknown location"
    end
    remember room as rooms[name]
    if room.visited is equal to false
        return room.description + " (You have never been here before.)"
    otherwise
        return room.description
    end
end

; END OF ROOMS.MODULE