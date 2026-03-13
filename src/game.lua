local game = {}

local function sorted_keys(flags)
  local keys = {}

  for key, enabled in pairs(flags) do
    if enabled then
      keys[#keys + 1] = key
    end
  end

  table.sort(keys)
  return keys
end

function game.new_round(word)
  return {
    word = word,
    guessed = {},
    wrong_attempts = 0,
    status_message = nil,
  }
end

function game.pick_word(words, excluded_word)
  if excluded_word == nil then
    return words[math.random(1, #words)]
  end

  local candidates = {}

  for _, word in ipairs(words) do
    if word ~= excluded_word then
      candidates[#candidates + 1] = word
    end
  end

  if #candidates == 0 then
    return excluded_word
  end

  return candidates[math.random(1, #candidates)]
end

function game.mask_word(word, guessed)
  local characters = {}

  for index = 1, #word do
    local letter = word:sub(index, index)

    if guessed[letter] then
      characters[#characters + 1] = letter
    else
      characters[#characters + 1] = "*"
    end
  end

  return table.concat(characters)
end

function game.is_solved(masked_word)
  return not masked_word:find("%*")
end

function game.count_revealed(masked_word)
  local total = 0

  for index = 1, #masked_word do
    if masked_word:sub(index, index) ~= "*" then
      total = total + 1
    end
  end

  return total
end

function game.is_victorious(round)
  return game.is_solved(game.mask_word(round.word, round.guessed))
end

function game.is_defeated(round, max_wrong_attempts)
  return round.wrong_attempts >= max_wrong_attempts
end

function game.analyze_guesses(word, guessed)
  local correct_letters = {}
  local wrong_letters = {}

  for letter, enabled in pairs(guessed) do
    if enabled then
      if word:find(letter, 1, true) then
        correct_letters[letter] = true
      else
        wrong_letters[letter] = true
      end
    end
  end

  return sorted_keys(correct_letters), sorted_keys(wrong_letters)
end

function game.apply_guess(round, guess, max_wrong_attempts)
  if round.guessed[guess] then
    round.status_message = ("ℹ️  '%s' já foi tentada. Não perde tentativa."):format(guess)
    return
  end

  round.guessed[guess] = true

  if round.word:find(guess, 1, true) then
    round.status_message = ("✅  '%s' está na palavra! Dano causado!"):format(guess)
    return
  end

  round.wrong_attempts = round.wrong_attempts + 1

  local damage = math.floor(100 / max_wrong_attempts)
  local remaining = max_wrong_attempts - round.wrong_attempts

  round.status_message = ("❌  '%s' não está. Hit: -%d%% HP. Restantes: %d."):format(
    guess,
    damage,
    remaining
  )
end

return game