class Battle::Battler
  #Modificaciones para las formas de Reshiram, Zekrom y Kyurem
  alias new_forms_pbCheckForm pbCheckForm
  def pbCheckForm(endOfRound = false)
    new_forms_pbCheckForm(endOfRound)
    return if fainted? || @effects[PBEffects::Transform]
    f = MultipleForms.call("getFormOnBattle", @pokemon)
    pbChangeForm(f, _INTL("")) if f
  end

  def pbProcessTurn(choice, tryFlee = true)
    return false if fainted?
    # Wild roaming Pokémon always flee if possible
    if tryFlee && wild? && @battle.rules[:roamer_flees] && @battle.pbCanRun?(@index)
      pbBeginTurn(choice)
      pbSEPlay("Battle flee")
      @battle.pbDisplay(_INTL("¡{1} ha huido del combate!", pbThis))
      @battle.decision = Battle::Outcome::FLEE
      pbEndTurn(choice)
      return true
    end
    # Shift with the battler next to this one
    if choice[0] == :Shift
      idxOther = -1
      case @battle.pbSideSize(@index)
      when 2
        idxOther = (@index + 2) % 4
      when 3
        if @index != 2 && @index != 3   # If not in middle spot already
          idxOther = (@index.even?) ? 2 : 3
        end
      end
      if idxOther >= 0
        @battle.pbSwapBattlers(@index, idxOther)
        case @battle.pbSideSize(@index)
        when 2
          @battle.pbDisplay(_INTL("¡{1} se ha desplazado!", pbThis))
        when 3
          @battle.pbDisplay(_INTL("¡{1} se movió al centro!", pbThis))
        end
      end
      pbBeginTurn(choice)
      pbCancelMoves(false)
      @lastRoundMoved = @battle.turnCount   # Done something this round
      return true
    end
    # If this battler's action for this round wasn't "use a move"
    if choice[0] != :UseMove
      # Clean up effects that end at battler's turn
      pbBeginTurn(choice)
      pbEndTurn(choice)
      return false
    end
    
    f = MultipleForms.call("getFormOnAttack", @pokemon, choice[2].id)
    pbChangeForm(f, _INTL("")) if f

    # Use the move
    PBDebug.log("[Use move] #{pbThis} (#{@index}) usó #{choice[2].name}")
    @battle.clearStagesChangeRecords
    PBDebug.logonerr { pbUseMove(choice, choice[2] == @battle.struggle) }
    
    pbChangeForm(f - 1, _INTL("")) if f

    @battle.checkStatChangeResponses
    @battle.pbJudge
    # Update priority order
    @battle.pbCalculatePriority if Settings::RECALCULATE_TURN_ORDER_AFTER_SPEED_CHANGES
    return true
  end
end



MultipleForms.register(:RESHIRAM, {
  "getFormOnBattle" => proc { |pkmn|
    if pkmn.ability == :TURBOBLAZE && pkmn.form == 0
      next 1
    end
  },
  "getFormOnLeavingBattle" => proc { |pkmn, battle, usedInBattle, endBattle|
    next 0 if pkmn.form >= 1
  }
})

MultipleForms.register(:ZEKROM, {
  "getFormOnBattle" => proc { |pkmn|
    if pkmn.ability == :TERAVOLT && pkmn.form == 0
      next 1
    end
  },
  "getFormOnLeavingBattle" => proc { |pkmn, battle, usedInBattle, endBattle|
    next 0 if pkmn.form >= 1
  }
})

MultipleForms.register(:KYUREM, {
  "getFormOnBattle" => proc { |pkmn|
    next pkmn.form + 2 if pkmn.form == 1 || pkmn.form == 2
  },
  "getFormOnLeavingBattle" => proc { |pkmn, battle, usedInBattle, endBattle|
    next pkmn.form - 2 if pkmn.form >= 3   # Fused forms stop glowing
  },
  "onSetForm" => proc { |pkmn, form, oldForm|
    case form
    when 0   # Normal
      pkmn.moves.each_with_index do |move, i|
        case move.id
        when :ICEBURN, :FREEZESHOCK
          next if !GameData::Move.exists?(:GLACIATE)
          if pkmn.hasMove?(:GLACIATE)
            pkmn.moves[i] = nil
          else
            move.id = :GLACIATE
          end
        when :FUSIONFLARE, :FUSIONBOLT
          next if !GameData::Move.exists?(:SCARYFACE)
          if pkmn.hasMove?(:SCARYFACE)
            pkmn.moves[i] = nil
          else
            move.id = :SCARYFACE
          end
        end
        pkmn.moves.compact!
      end
    when 1   # White
      pkmn.moves.each do |move|
        case move.id
        when :GLACIATE
          next if !GameData::Move.exists?(:ICEBURN) || pkmn.hasMove?(:ICEBURN)
          move.id = :ICEBURN
        when :SCARYFACE
          next if !GameData::Move.exists?(:FUSIONFLARE) || pkmn.hasMove?(:FUSIONFLARE)
          move.id = :FUSIONFLARE
        end
      end
    when 2   # Black
      pkmn.moves.each do |move|
        case move.id
        when :GLACIATE
          next if !GameData::Move.exists?(:FREEZESHOCK) || pkmn.hasMove?(:FREEZESHOCK)
          move.id = :FREEZESHOCK
        when :SCARYFACE
          next if !GameData::Move.exists?(:FUSIONBOLT) || pkmn.hasMove?(:FUSIONBOLT)
          move.id = :FUSIONBOLT
        end
      end
    end
  }
})

MultipleForms.register(:XERNEAS, {
  "getFormOnBattle" => proc { |pkmn|
    if pkmn.ability == :FAIRYAURA && pkmn.form == 0
      next 1
    end
  },
  "getFormOnLeavingBattle" => proc { |pkmn, battle, usedInBattle, endBattle|
    next 0 if endBattle
  }
})

MultipleForms.register(:SOLGALEO, {
  "getFormOnAttack" => proc { |pkmn, move|
    if pkmn.form == 0 && (move == :SUNSTEELSTRIKE || move == :SEARINGSUNRAZESMASH)
      next 1
    end
  }
})

MultipleForms.register(:LUNALA, {
  "getFormOnAttack" => proc { |pkmn, move|
    if pkmn.form == 0 && (move == :MOONGEISTBEAM || move == :MENACINGMOONRAZEMAELSTROM)
      next 1
    end
  }
})

MultipleForms.register(:MARSHADOW, {
  "getFormOnAttack" => proc { |pkmn, move|
    if pkmn.form == 0 && move == :SOULSTEALING7STARSTRIKE
      next 1
    end
  }
})

MultipleForms.register(:ZACIAN, {
  "getFormOnBattle" => proc { |pkmn|
    if pkmn.form == 0 && pkmn.hasItem?(:RUSTEDSWORD)
      next 1
    end
  },
  "changePokemonOnStartingBattle" => proc { |pkmn, battle|
    if GameData::Move.exists?(:BEHEMOTHBLADE) && pkmn.hasItem?(:RUSTEDSWORD)
      pkmn.moves.each { |move| move.id = :BEHEMOTHBLADE if move.id == :IRONHEAD }
    end
  },
  "getFormOnLeavingBattle" => proc { |pkmn, battle, usedInBattle, endBattle|
    next 0 if endBattle
  },
  "changePokemonOnLeavingBattle" => proc { |pkmn, battle, usedInBattle, endBattle|
    if endBattle
      pkmn.moves.each { |move| move.id = :IRONHEAD if move.id == :BEHEMOTHBLADE }
    end
  },
  "getFormOnAttack" => proc { |pkmn, move|
    if pkmn.form == 1 && move == :BEHEMOTHBLADE
      next 2
    end
  }
})

MultipleForms.register(:ZAMAZENTA, {
  "getFormOnBattle" => proc { |pkmn|
    if pkmn.form == 0 && pkmn.hasItem?(:RUSTEDSHIELD)
      next 1
    end
  },
  "changePokemonOnStartingBattle" => proc { |pkmn, battle|
    if GameData::Move.exists?(:BEHEMOTHBASH) && pkmn.hasItem?(:RUSTEDSHIELD)
      pkmn.moves.each { |move| move.id = :BEHEMOTHBASH if move.id == :IRONHEAD }
    end
  },
  "getFormOnLeavingBattle" => proc { |pkmn, battle, usedInBattle, endBattle|
    next 0 if endBattle
  },
  "changePokemonOnLeavingBattle" => proc { |pkmn, battle, usedInBattle, endBattle|
    if endBattle
      pkmn.moves.each { |move| move.id = :IRONHEAD if move.id == :BEHEMOTHBASH }
    end
  },
  "getFormOnAttack" => proc { |pkmn, move|
    if pkmn.form == 1 && move == :BEHEMOTHBASH
      next 2
    end
  }
})