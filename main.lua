local config = require("src.config")
local pokemon = require("src.data.pokemon")
local game = require("src.game")
local input = require("src.ui.input")
local screens = require("src.ui.screens")
local terminal = require("src.ui.terminal")

local function seed_random()
  math.randomseed(os.time())
end

local function handle_read_error(error_kind)
  if error_kind == "eof" then
    screens.show_exit_message("Entrada encerrada (EOF).")
    return "quit"
  end

  return nil
end

local function play_round(word)
  local round = game.new_round(word)

  while not game.is_defeated(round, config.max_wrong_attempts) do
    local prompt = screens.render_battle(round)

    if game.is_victorious(round) then
      return screens.show_victory_menu(round.word)
    end

    local guess, read_error = input.read_guess(prompt)

    if guess == nil then
      local action = handle_read_error(read_error)
      if action then
        return action
      end

      round.status_message = read_error
    else
      game.apply_guess(round, guess, config.max_wrong_attempts)
    end
  end

  return screens.show_defeat_menu(round.word)
end

terminal.setup_utf8()
seed_random()

local current_word = nil
local running = screens.show_start_screen() ~= "quit"

while running do
  if current_word == nil then
    current_word = game.pick_word(pokemon.words)
  end

  local action = play_round(current_word)

  if action == "quit" then
    running = false
  elseif action == "new" then
    current_word = game.pick_word(pokemon.words, current_word)
  end
end

terminal.clear()
print("\nAté a próxima!")