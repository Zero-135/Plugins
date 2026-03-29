ItemHandlers::UsableOnPokemon.add(:PIKACHUCATALOG, proc { |item, pkmn|
  next pkmn.isSpecies?(:PIKACHU) && pkmn.able?
})

ItemHandlers::UseOnPokemon.add(:PIKACHUCATALOG, proc { |item, qty, pkmn, scene|
  if !pkmn.isSpecies?(:PIKACHU) || pkmn.form < 2 || pkmn.form > 7
    scene.pbDisplay(_INTL("No tendría efecto."))
    next false
  elsif pkmn.fainted?
    scene.pbDisplay(_INTL("No se puede usar en Pokémon debilitados."))
    next false
  end
  choices = [
    _INTL("Forma Coqueta"),
    _INTL("Forma Aristócrata"),
    _INTL("Forma Enmascarada"),
    _INTL("Forma Erudita"),
    _INTL("Forma Superstar"),
    _INTL("Forma Roquera"),
    _INTL("Cancelar")
  ]
  new_form = scene.pbShowCommands(_INTL("¿Qué disfraz te gustaría ponerle?"), choices, pkmn.form-2)
  if new_form == pkmn.form - 2
    scene.pbDisplay(_INTL("No tendría ningún efecto."))
    next false
  elsif new_form >= 0 && new_form < choices.length - 1
    pkmn.setForm(new_form + 2) do
      scene.pbRefresh
      scene.pbDisplay(_INTL("¡{1} se disfrazó!", pkmn.name))
    end
    next true
  end
  next false
})

ItemHandlers::UsableOnPokemon.add(:SCISSORS, proc { |item, pkmn|
  next pkmn.isSpecies?(FURFROU) && pkmn.able?
})

ItemHandlers::UseOnPokemon.add(:SCISSORS, proc { |item, qty, pkmn, scene|
  if !pkmn.isSpecies?(:FURFROU)
    scene.pbDisplay(_INTL("No tendría efecto."))
    next false
  elsif pkmn.fainted?
    scene.pbDisplay(_INTL("No se puede usar en Pokémon debilitados."))
    next false
  end
  choices = [
    _INTL("Corte Natural"),
    _INTL("Corte Corazón"),
    _INTL("Corte Estrella"),
    _INTL("Corte Rombo"),
    _INTL("Corte Señorita"),
    _INTL("Corte Dama"),
    _INTL("Corte Caballero"),
    _INTL("Corte Aristocrático"),
    _INTL("Corte Kabuki"),
    _INTL("Corte Faraónico"),
    _INTL("Cancelar")
  ]
  new_form = scene.pbShowCommands(_INTL("¿Qué corte te gustaría hacerle?"), choices, pkmn.form)
  if new_form == pkmn.form
    scene.pbDisplay(_INTL("No tendría ningún efecto."))
    next false
  elsif new_form >= 0 && new_form < choices.length - 1
    pkmn.form = new_form
    scene.pbRefresh
    scene.pbDisplay(_INTL("¡{1} cambio de corte!", pkmn.name))
    next true
  end
  next false
})