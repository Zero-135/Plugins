#Evoluciones en Batalla
class Battle
  alias battle_pbGainExpOne pbGainExpOne
  def pbGainExpOne(idxParty, defeatedBattler, numPartic, expShare, expAll, showMessages = true)
    pkmn = pbParty(0)[idxParty]
    old_level = pkmn.level
    battle_pbGainExpOne(idxParty, defeatedBattler, numPartic, expShare, expAll, showMessages)
    new_level = pkmn.level

    return if new_level <= old_level

    new_species = pkmn.check_evolution_on_level_up
    return if !new_species

    pbFadeOutInWithMusic do
      evo = PokemonEvolutionScene.new
      evo.pbStartScreen(pkmn, new_species)
      evo.pbEvolution
      evo.pbEndScreen
    end

    battler = @battlers.find { |b| b && b.pokemon.equal?(pkmn) }
    updateBattler(battler, @scene)
  end
  
  def pbPlayerDisplayParty(idxBattler = 0)
    partyOrders = pbPartyOrder(idxBattler)
    idxStart, _idxEnd = pbTeamIndexRangeFromBattlerIndex(idxBattler)
    ret = []
    (partyOrders.length...pbParty(idxBattler).length).each do |i|
      partyOrders << i
    end
    eachInTeamFromBattlerIndex(idxBattler) { |pkmn, i| ret[partyOrders[i] - idxStart] = pkmn }
    return ret
  end
end

#Metodo para actualizar el sprite luego de evolucionar
def updateBattler(battler, scene)
  if battler
    idxBattler = battler.index
    battler.pbUpdate(true)
    scene.pbChangePokemon(battler, battler.pokemon)
    scene.pbRefreshOne(idxBattler)
  end
end

#Evoluciones por Piedra
ItemHandlers::BattleUseOnPokemon.addIf(:evolution_stones,
  proc { |item| GameData::Item.get(item).is_evolution_stone? },
  proc { |item, pokemon, battler, choices, scene|
  if pokemon.shadowPokemon?
    scene.pbDisplay(_INTL("No tendría ningún efecto."))
    next false
  end
  newspecies = pokemon.check_evolution_on_use_item(item)
  if newspecies
    pbFadeOutInWithMusic do
      evo = PokemonEvolutionScene.new
      evo.pbStartScreen(pokemon, newspecies)
      evo.pbEvolution(false)
      evo.pbEndScreen
      if scene.is_a?(PokemonPartyScreen)
        scene.pbRefreshAnnotations(proc { |p| !p.check_evolution_on_use_item(item).nil? })
        scene.pbRefresh
      end
    end
    updateBattler(battler, scene)
    next true
  end
  scene.pbDisplay(_INTL("No tendría ningún efecto."))
  next false
})

#Correccion "APTO" en Bolsa al momento de usar una Piedra Evolutiva
alias _oldpbBattleAnimation pbBattleAnimation
def pbBattleAnimation(*args, &block)
  _oldpbBattleAnimation(*args, &block)
  $PokemonBattle = nil
end

class Battle
  alias _store_battle initialize
  def initialize(*args)
    _store_battle(*args)
    $PokemonBattle = self
  end
end

class PokemonBag_Scene
  alias old_pbUpdateAnnotation pbUpdateAnnotation
  def pbUpdateAnnotation
    if $game_temp.in_battle
      itemwindow = @sprites["itemlist"]
      item       = itemwindow.item
      itm        = GameData::Item.get(item) if item

      orderBattle = $PokemonBattle.pbPartyOrder(0)
      new_party = []
      orderBattle.each do |i|
        pkmn = $player.party[i]
        new_party << pkmn if pkmn
      end
      
      if @bag.last_viewed_pocket == 1 && item #Items Pocket
        annotations = nil
        annotations = []
        color_annotations=[]
        if itm.is_evolution_stone?
          for i in new_party
            elig = i.check_evolution_on_use_item(itm)
            annotations.push((elig) ? _INTL("APTO") : _INTL("NO APTO"))
            color_annotations.push((elig) ? nil : true)
          end
        else
          for i in 0...Settings::MAX_PARTY_SIZE
            @sprites["pokemon#{i}"].text = annotations[i] if  annotations
            @sprites["pokemon#{i}"].text_color = color_annotations[i] if annotations
          end
        end
        for i in 0...Settings::MAX_PARTY_SIZE
          @sprites["pokemon#{i}"].text = annotations[i] if  annotations
          @sprites["pokemon#{i}"].text_color = color_annotations[i] if annotations
        end
      else
        old_pbUpdateAnnotation
      end
    else
      old_pbUpdateAnnotation
    end
  end
end

#Evolucion por RareCandy
ItemHandlers::BattleUseOnPokemon.add(:RARECANDY, proc { |item, pokemon, battler, choices, scene|
  if pokemon.shadowPokemon?
    scene.pbDisplay(_INTL("No tendría ningún efecto."))
    next false
  end
  if pokemon.level >= GameData::GrowthRate.max_level
    new_species = pokemon.check_evolution_on_level_up
    if !Settings::RARE_CANDY_USABLE_AT_MAX_LEVEL || !new_species
      scene.pbDisplay(_INTL("No tendría ningún efecto."))
      next false
    end
    # Check for evolution
    pbFadeOutInWithMusic do
      evo = PokemonEvolutionScene.new
      evo.pbStartScreen(pokemon, new_species)
      evo.pbEvolution
      evo.pbEndScreen
      scene.pbRefresh if scene.is_a?(PokemonPartyScreen)
    end
    updateBattler(battler, scene)
    next true
  end
  # Level up
  pbSEPlay("Pokemon level up")
  pbChangeLevel(pokemon, pokemon.level + 1, scene)
  updateBattler(battler, scene)
  next true
})

#Cambios Following Pokemon
class Battle
  alias following_pbEndOfBattle pbEndOfBattle
  def pbEndOfBattle
    ret = following_pbEndOfBattle
    FollowingPkmn.refresh(false) if defined?(FollowingPkmn)
    return ret
  end
end