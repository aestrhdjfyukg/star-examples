; ITEMS.MODULE - Item definitions and item management

use "utils.st" as utils

; Create a weapon item
create action create_weapon(name as "sword", damage as 5, value as 10, description as "")
    remember item as {
        type: "weapon",
        name: name,
        damage: damage,
        value: value,
        description: description
    }
    return item
end

; Create an armor item
create action create_armor(name as "armor", defense as 2, value as 10, description as "")
    remember item as {
        type: "armor",
        name: name,
        defense: defense,
        value: value,
        description: description
    }
    return item
end

; Create a potion item
create action create_potion(name as "potion", heal_amount as 20, value as 15, description as "")
    remember item as {
        type: "potion",
        name: name,
        heal_amount: heal_amount,
        value: value,
        description: description
    }
    return item
end

; Create a quest item
create action create_quest_item(name as "item", value as 0, description as "")
    remember item as {
        type: "quest",
        name: name,
        value: value,
        description: description
    }
    return item
end

; Get all predefined weapons
create action get_all_weapons()
    remember weapons as []
    add create_weapon("rusty sword", 2, 5, "A dull blade with nicks in the edge") to weapons
    add create_weapon("iron sword", 5, 25, "A sturdy iron blade") to weapons
    add create_weapon("steel sword", 9, 75, "A well-crafted steel sword") to weapons
    add create_weapon("mage staff", 3, 40, "A wooden staff topped with a crystal") to weapons
    add create_weapon("rogue daggers", 4, 35, "A pair of finely balanced daggers") to weapons
    add create_weapon("dragon slayer", 15, 500, "A legendary blade forged to kill dragons") to weapons
    return weapons
end

; Get all predefined armor
create action get_all_armor()
    remember armor_list as []
    add create_armor("cloth tunic", 1, 5, "Simple cotton clothing") to armor_list
    add create_armor("leather armor", 3, 25, "Hardened leather protection") to armor_list
    add create_armor("chain mail", 6, 75, "Interlinked metal rings") to armor_list
    add create_armor("plate armor", 10, 200, "Full plate armor") to armor_list
    add create_armor("dragon scale", 14, 500, "Armor made from dragon scales") to armor_list
    return armor_list
end

; Get all predefined potions
create action get_all_potions()
    remember potions as []
    add create_potion("minor health potion", 25, 15, "Restores 25 HP") to potions
    add create_potion("health potion", 50, 35, "Restores 50 HP") to potions
    add create_potion("greater health potion", 100, 75, "Restores 100 HP") to potions
    add create_potion("elixir of vitality", 200, 150, "Restores 200 HP") to potions
    return potions
end

; Get all predefined quest items
create action get_all_quest_items()
    remember items as []
    add create_quest_item("ancient key", 0, "A rusted key from an ancient tomb") to items
    add create_quest_item("crystal shard", 0, "A glowing shard of unknown origin") to items
    add create_quest_item("dragon tooth", 0, "A massive tooth from a fallen dragon") to items
    add create_quest_item("royal signet", 0, "The signet ring of the king") to items
    return items
end

; Find item by name in a list
create action find_item_by_name(item_list as [], name as "")
    repeat for each item in item_list
        if item.name is equal to name
            return item
        end
    end
    return null
end

; Calculate total value of items in a list
create action calculate_total_value(item_list as [])
    remember total as 0
    repeat for each item in item_list
        change total by item.value
    end
    return total
end

; Filter items by type
create action filter_items_by_type(item_list as [], type_name as "")
    remember filtered as []
    repeat for each item in item_list
        if item.type is equal to type_name
            add item to filtered
        end
    end
    return filtered
end

; Get item description
create action get_item_description(item as {})
    if item.type is equal to "weapon"
        return "${item.description} (Damage: ${item.damage}, Value: ${item.value} gold)"
    otherwise
        if item.type is equal to "armor"
            return "${item.description} (Defense: ${item.defense}, Value: ${item.value} gold)"
        otherwise
            if item.type is equal to "potion"
                return "${item.description} (Heals: ${item.heal_amount} HP, Value: ${item.value} gold)"
            otherwise
                return "${item.description} (Value: ${item.value} gold)"
            end
        end
    end
end

; END OF ITEMS.MODULE