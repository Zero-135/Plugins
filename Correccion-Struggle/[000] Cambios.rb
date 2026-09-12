class Battle
  def pbRegisterMove(idxBattler, idxMove, showMessages = true)
    battler = @battlers[idxBattler]
    move = battler.moves[idxMove]
    return false if !pbCanChooseMove?(idxBattler, idxMove, showMessages)
    if move.id == :STRUGGLE
      @choices[idxBattler][0] = :UseMove    # "Use move"
      @choices[idxBattler][1] = -1          # Index of move to be used
      @choices[idxBattler][2] = @struggle   # Struggle Battle::Move object
      @choices[idxBattler][3] = -1          # No target chosen yet
    else
      @choices[idxBattler][0] = :UseMove   # "Use move"
      @choices[idxBattler][1] = idxMove    # Index of move to be used
      @choices[idxBattler][2] = move       # Battle::Move object
      @choices[idxBattler][3] = -1         # No target chosen yet
    end
    return true
  end
end