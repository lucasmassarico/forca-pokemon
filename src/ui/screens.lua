local config = require("src.config")
local pokemon = require("src.data.pokemon")
local game = require("src.game")
local text = require("src.utils.text")
local ansi = require("src.ui.ansi")
local art = require("src.ui.art")
local input = require("src.ui.input")
local terminal = require("src.ui.terminal")

local screens = {}

local function get_art_width()
  return terminal.max_visible_len(art.get_lines())
end

local function hp_bar(wrong_attempts, max_wrong_attempts)
  local remaining = max_wrong_attempts - wrong_attempts
  local percent = math.floor((remaining / max_wrong_attempts) * 100 + 0.5)

  local filled = math.floor(percent / 10 + 0.0001)
  if filled < 0 then filled = 0 end
  if filled > 10 then filled = 10 end

  local bar = string.rep("█", filled) .. string.rep("░", 10 - filled)
  return bar, percent, remaining
end

local function pad_right(line, width)
  local length = terminal.visible_len(line)

  if length >= width then
    return line
  end

  return line .. string.rep(" ", width - length)
end

local function right_align(line, width)
  local length = terminal.visible_len(line)

  if length >= width then
    return line
  end

  return string.rep(" ", width - length) .. line
end

local function build_box(inner_width)
  local function border(char)
    return "+" .. string.rep(char, inner_width) .. "+"
  end

  local function text_line(line)
    return "|" .. pad_right(line, inner_width) .. "|"
  end

  local function center_line(line)
    local length = terminal.visible_len(line)

    if length >= inner_width then
      return "|" .. line .. "|"
    end

    local left = math.floor((inner_width - length) / 2)
    local right = inner_width - length - left

    return "|" .. string.rep(" ", left) .. line .. string.rep(" ", right) .. "|"
  end

  return border, text_line, center_line
end

local function list_or_empty(values)
  if #values == 0 then
    return "(nenhum)"
  end

  return table.concat(values, ", ")
end

local function color_status(message)
  if not message or message == "" then
    return nil
  end

  if message:find("Entrada inválida", 1, true) then
    return ansi.yellow .. "⚠️  " .. message .. ansi.reset
  end

  if message:find("❌", 1, true) then
    return ansi.red .. message .. ansi.reset
  end

  if message:find("✅", 1, true) then
    return ansi.yellow .. message .. ansi.reset
  end

  return ansi.white .. message .. ansi.reset
end

local function build_header(title, width)
  return {
    terminal.center_inside_width(ansi.bold_on .. string.rep("=", 40) .. ansi.bold_off, width),
    terminal.center_inside_width(ansi.bold_on .. title .. ansi.bold_off, width),
    terminal.center_inside_width(ansi.bold_on .. string.rep("=", 40) .. ansi.bold_off, width),
    "",
  }
end

local function append_options(lines, options, selected_index, width)
  for index, label in ipairs(options) do
    if index == selected_index then
      lines[#lines + 1] = terminal.center_inside_width(
        ansi.yellow .. ansi.bold_on .. ("➤ %s"):format(label) .. ansi.bold_off .. ansi.reset,
        width
      )
    else
      lines[#lines + 1] = terminal.center_inside_width(("  %s"):format(label), width)
    end
  end
end

local function run_menu(build_lines, actions, selected_index, fallback_prompt, direct_actions)
  local key_reader = input.start_windows_key_reader()

  if key_reader then
    while true do
      terminal.render_centered(build_lines(selected_index))
      local key = input.read_menu_key(key_reader)

      if key == "up" then
        selected_index = selected_index - 1
        if selected_index < 1 then
          selected_index = #actions
        end
      elseif key == "down" then
        selected_index = selected_index + 1
        if selected_index > #actions then
          selected_index = 1
        end
      elseif key == "enter" then
        key_reader:close()
        terminal.clear_fast()
        return actions[selected_index]
      elseif direct_actions[key] then
        key_reader:close()
        terminal.clear_fast()
        return direct_actions[key]
      elseif key == "quit" then
        key_reader:close()
        terminal.clear_fast()
        return "quit"
      end
    end
  end

  while true do
    terminal.render_centered(build_lines(selected_index))
    io.write("\n" .. fallback_prompt)

    local command = text.trim((io.read() or "")):lower()

    if command == "w" then
      selected_index = selected_index - 1
      if selected_index < 1 then
        selected_index = #actions
      end
    elseif command == "s" then
      selected_index = selected_index + 1
      if selected_index > #actions then
        selected_index = 1
      end
    elseif direct_actions[command] then
      terminal.clear_fast()
      return direct_actions[command]
    elseif command == "q" then
      terminal.clear_fast()
      return "quit"
    elseif command == "" then
      terminal.clear_fast()
      return actions[selected_index]
    end
  end
end

local function build_start_screen_lines(selected_index)
  local width = get_art_width()
  local lines = build_header("FORCA POKEMON", width)

  for _, line in ipairs(art.get_lines()) do
    lines[#lines + 1] = line
  end

  lines[#lines + 1] = ""
  lines[#lines + 1] = terminal.center_inside_width("Use ↑/↓ e Enter", width)
  lines[#lines + 1] = ""

  append_options(lines, { "Iniciar", "Sair" }, selected_index, width)

  return lines
end

local function build_outcome_screen_lines(title, body_lines, selected_index)
  local width = get_art_width()
  local lines = build_header(title, width)

  for _, line in ipairs(body_lines) do
    lines[#lines + 1] = terminal.center_inside_width(line, width)
  end

  lines[#lines + 1] = ""
  lines[#lines + 1] = terminal.center_inside_width("Use ↑/↓ e Enter", width)
  lines[#lines + 1] = ""

  append_options(lines, { "Resetar", "Novo jogo", "Sair" }, selected_index, width)

  return lines
end

local function build_battle_lines(round)
  local player_bar, player_percent, remaining_attempts = hp_bar(round.wrong_attempts, config.max_wrong_attempts)
  local masked_word = game.mask_word(round.word, round.guessed)
  local revealed = game.count_revealed(masked_word)
  local correct_letters, wrong_letters = game.analyze_guesses(round.word, round.guessed)
  local hint = pokemon.hints[round.word] or "Dica: chute uma letra de a-z."

  local enemy_total = #round.word
  local enemy_remaining = enemy_total - revealed
  local enemy_percent = math.floor((enemy_remaining / enemy_total) * 100 + 0.5)

  local enemy_filled = math.floor(enemy_percent / 10 + 0.0001)
  if enemy_filled < 0 then enemy_filled = 0 end
  if enemy_filled > 10 then enemy_filled = 10 end

  local enemy_bar = string.rep("█", enemy_filled) .. string.rep("░", 10 - enemy_filled)
  local enemy_name = text.spaced(masked_word):upper()

  local art_lines = art.get_lines()
  local block_width = terminal.max_visible_len(art_lines)
  local main_border, main_text, main_center = build_box(block_width - 2)

  local enemy_name_line = (" %s Lv%d"):format(enemy_name, config.enemy_level)
  local enemy_hp_line = ("HP [%s] %d%%"):format(enemy_bar, enemy_percent)
  local enemy_inner_width = terminal.max_visible_len({ enemy_name_line, enemy_hp_line })

  if enemy_inner_width < 24 then enemy_inner_width = 24 end
  if enemy_inner_width > block_width - 2 then enemy_inner_width = block_width - 2 end

  local enemy_border, _, enemy_center = build_box(enemy_inner_width)

  local player_name_line = (" %s Lv%d"):format(config.player_name, config.player_level)
  local player_hp_line = ("HP [%s] %d%%"):format(player_bar, player_percent)
  local player_inner_width = terminal.max_visible_len({ player_name_line, player_hp_line })

  if player_inner_width < 24 then player_inner_width = 24 end
  if player_inner_width > block_width - 2 then player_inner_width = block_width - 2 end

  local player_border, _, player_center = build_box(player_inner_width)

  local function centered(line)
    return terminal.center_inside_width(line, block_width)
  end

  local lines = {}

  lines[#lines + 1] = centered(ansi.bold_on .. main_border("=") .. ansi.bold_off)
  lines[#lines + 1] = centered(ansi.bold_on .. main_center(config.battle_title) .. ansi.bold_off)
  lines[#lines + 1] = centered(ansi.bold_on .. main_border("=") .. ansi.bold_off)
  lines[#lines + 1] = ""

  lines[#lines + 1] = enemy_border("-")
  lines[#lines + 1] = enemy_center(enemy_name_line)
  lines[#lines + 1] = enemy_center(enemy_hp_line)
  lines[#lines + 1] = enemy_border("-")
  lines[#lines + 1] = ""

  lines[#lines + 1] = centered(main_border("-"))
  lines[#lines + 1] = centered(main_center(ansi.bold_on .. "PALAVRA" .. ansi.bold_off))
  lines[#lines + 1] = centered(main_center(""))
  lines[#lines + 1] = centered(main_center(text.spaced(masked_word):upper()))
  lines[#lines + 1] = centered(main_center(""))
  lines[#lines + 1] = centered("|" .. string.rep("-", block_width - 2) .. "|")
  lines[#lines + 1] = centered(main_center(("Progresso: %d/%d letras"):format(revealed, #round.word)))
  lines[#lines + 1] = centered(main_border("-"))
  lines[#lines + 1] = ""

  lines[#lines + 1] = centered(main_border("-"))
  lines[#lines + 1] = centered(main_text(("Acertos: %s"):format(list_or_empty(correct_letters))))
  lines[#lines + 1] = centered(main_text(("Erros (%d/%d - %d): %s"):format(
    round.wrong_attempts,
    config.max_wrong_attempts,
    remaining_attempts,
    list_or_empty(wrong_letters)
  )))
  lines[#lines + 1] = centered(main_border("-"))
  lines[#lines + 1] = ""

  lines[#lines + 1] = right_align(player_border("-"), block_width)
  lines[#lines + 1] = right_align(player_center(player_name_line), block_width)
  lines[#lines + 1] = right_align(player_center(player_hp_line), block_width)
  lines[#lines + 1] = right_align(player_border("-"), block_width)
  lines[#lines + 1] = ""

  local status_line = color_status(round.status_message) or " "
  lines[#lines + 1] = centered(status_line)
  lines[#lines + 1] = centered(ansi.white .. hint .. ansi.reset)
  lines[#lines + 1] = ""

  return lines
end

function screens.render_battle(round)
  local lines = build_battle_lines(round)
  local left_pad = terminal.render_centered_with_pad(lines)

  return left_pad .. terminal.center_inside_width("Chute 1 letra (a-z): ", get_art_width())
end

function screens.show_start_screen()
  return run_menu(
    build_start_screen_lines,
    { "start", "quit" },
    1,
    "Comando [w=up, s=down, enter=confirmar, 1=iniciar, 2=sair]: ",
    {
      ["1"] = "start",
      ["2"] = "quit",
    }
  )
end

function screens.show_victory_menu(word)
  return run_menu(
    function(selected_index)
      return build_outcome_screen_lines("VITORIA!", {
        ("Voce venceu! A palavra era: %s"):format(word),
      }, selected_index)
    end,
    { "reset", "new", "quit" },
    2,
    "Comando [w=up, s=down, enter=confirmar, 1=resetar, 2=novo, 3=sair]: ",
    {
      ["1"] = "reset",
      ["2"] = "new",
      ["3"] = "quit",
    }
  )
end

function screens.show_defeat_menu(word)
  return run_menu(
    function(selected_index)
      return build_outcome_screen_lines("DERROTA", {
        "Charmander fainted!",
        ("A palavra era: %s"):format(word),
      }, selected_index)
    end,
    { "reset", "new", "quit" },
    2,
    "Comando [w=up, s=down, enter=confirmar, 1=resetar, 2=novo, 3=sair]: ",
    {
      ["1"] = "reset",
      ["2"] = "new",
      ["3"] = "quit",
    }
  )
end

function screens.show_exit_message(message)
  local width = get_art_width()
  local lines = build_header("SAINDO", width)
  lines[#lines + 1] = terminal.center_inside_width(message, width)
  terminal.render_centered(lines)
end

return screens
