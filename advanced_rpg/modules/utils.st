; UTILS.MODULE - Common utility functions for the RPG

; Clamp a value between min and max
create action clamp(value as 0, min_val as 0, max_val as 100)
    remember result as value
    if result is less than min_val
        set result to min_val
    otherwise
        if result is greater than max_val
            set result to max_val
        end
    end
    return result
end

; Roll a dice with given sides (1 to sides)
create action roll_dice(sides as 6)
    use random as r
    remember result as r.integer(1, sides)
    return result
end

; Roll multiple dice and sum them
create action roll_dice_multi(count as 1, sides as 6)
    remember total as 0
    remember i as 0
    repeat count times
        change total by roll_dice(sides)
        change i by 1
    end
    return total
end

; Format a number with comma separators (simple version)
create action format_number(value as 0)
    remember text_val as ""
    remember is_negative as false
    if value is less than 0
        set is_negative to true
        change value by -value * 2   ; negate
    end
    set text_val to text.uppercase("")
    ; Simple: just return the number as string via interpolation
    return "${value}"
end

; Calculate percentage
create action percent(part as 0, whole as 100)
    if whole is equal to 0
        return 0
    end
    return (part * 100) div whole
end

; Check if two values are approximately equal (within tolerance)
create action approx_equal(a as 0, b as 0, tolerance as 1)
    remember diff as a
    change diff by -b
    if diff is less than 0
        change diff by -diff * 2   ; absolute value
    end
    if diff is less than or equal to tolerance
        return true
    otherwise
        return false
    end
end

; Cap a value at maximum (no minimum)
create action cap_at(value as 0, maximum as 100)
    if value is greater than maximum
        return maximum
    otherwise
        return value
    end
end

; Floor a positive float to integer
create action floor_int(value as 0)
    if value is less than 0
        return value
    end
    use math as m
    return m.floor(value)
end

; Ceiling a positive float to integer
create action ceil_int(value as 0)
    if value is less than 0
        return value
    end
    use math as m
    return m.ceiling(value)
end

; Generate a random element from a list
create action random_from(list_in as [])
    use random as r
    remember len_val as text.length(list_in)
    if len_val is equal to 0
        return null
    end
    remember idx as r.integer(0, len_val - 1)
    return list_in at idx
end

; Shuffle a list (Fisher-Yates via random.shuffle)
create action shuffle_list(list_in as [])
    use random as r
    return r.shuffle(list_in)
end

; Clamp health between 0 and max
create action clamp_health(current as 0, maximum as 100)
    return clamp(current, 0, maximum)
end

; Calculate damage reduction from armor
create action reduce_damage(damage as 0, armor as 0)
    if armor is less than 0
        set armor to 0
    end
    remember reduction as armor
    change reduction by reduction  ; armor * 2 for simple reduction
    if reduction is greater than damage
        set reduction to damage
    end
    remember final_damage as damage
    change final_damage by -reduction
    if final_damage is less than 1
        set final_damage to 1
    end
    return final_damage
end

; END OF UTILS.MODULE