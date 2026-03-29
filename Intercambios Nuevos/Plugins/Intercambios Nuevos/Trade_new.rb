#Evolucion Shellmet y Karrablast
GameData::Evolution.register({
  :id            => :SPECIESLINKING,
  :parameter     => :Species,
  :use_item_proc => proc { |pkmn, parameter, item|
    next item == :LINKINGCORD && $player.has_species?(parameter)
  }
})

def pbChoosePokemonForTradeAnyPokemon(variableNumber, nameVarNumber)
  pbChooseTradablePokemon(variableNumber, nameVarNumber, proc { |pkmn|
    next true
  })
end

def pbStartTradeMySelf(pokemonIndex)
  $stats.trade_count += 1
  myPokemon = $player.party[pokemonIndex]
  yourPokemon = myPokemon
  resetmoves = false
  pbFadeOutInWithMusic do
    evo = PokemonTrade_Scene.new
    evo.pbStartScreen(myPokemon, yourPokemon, $player.name, $player.name)
    evo.pbTrade
    evo.pbEndScreen
  end
  $player.party[pokemonIndex] = yourPokemon
end