; SAVE_LOAD.MODULE - Save and load game state using files module

use json as json
use files as files
use time as time

; Save the game state to a file
create action save_game(player as {}, rooms as {}, quests as {}, filename as "savegame.json")
    remember save_data as {
        player: player,
        rooms: rooms,
        quests: quests,
        timestamp: time.date()
    }
    
    remember json_text as json.encode(save_data)
    do files.write(filename, json_text)
    return true
end

; Load the game state from a file
create action load_game(filename as "savegame.json")
    if files.exists(filename) is equal to false
        return {}
    end
    remember json_text as files.read(filename)
    remember save_data as json.parse(json_text)
    return save_data
end

; Delete a save file
create action delete_save(filename as "savegame.json")
    if files.exists(filename) is equal to true
        do files.delete(filename)
        return true
    end
    return false
end

; List available save files
create action list_saves()
    if files.exists("saves") is equal to false
        do files.create_folder("saves")
    end
    return files.list("saves")
end

; Save game to saves folder
create action save_game_slot(player as {}, rooms as {}, quests as {}, slot as 1)
    remember filename as "saves/save_${slot}.json"
    return save_game(player, rooms, quests, filename)
end

; Load game from saves folder
create action load_game_slot(slot as 1)
    remember filename as "saves/save_${slot}.json"
    return load_game(filename)
end

; Check if a save slot exists
create action save_slot_exists(slot as 1)
    remember filename as "saves/save_${slot}.json"
    return files.exists(filename)
end

; END OF SAVE_LOAD.MODULE