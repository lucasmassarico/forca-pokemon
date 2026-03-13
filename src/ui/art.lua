local ansi = require("src.ui.ansi")

local art = {}

function art.get_lines()
  local black = ansi.black
  local red = ansi.red
  local yellow = ansi.yellow
  local white = ansi.white
  local bold_on = ansi.bold_on
  local bold_off = ansi.bold_off
  local reset = ansi.reset

  return {
    "         " .. black .. "████████                  ██       ",
    "       " .. black .. "██" .. red .. bold_on .. "██████" .. bold_off .. "██" .. black .. "██              ██" .. red .. "██" .. black .. "██     ",
    "     " .. black .. "██" .. red .. bold_on .. "██████████" .. bold_off .. "██" .. black .. "██            ██" .. red .. "████" .. black .. "██   ",
    "     " .. black .. "██" .. red .. bold_on .. "████████████" .. bold_off .. black .. "██            ██" .. red .. "████" .. black .. "██   ",
    "   " .. black .. "██" .. red .. bold_on .. "██████████████" .. bold_off .. "██" .. black .. "██        ██" .. red .. "████" .. yellow .. "██" .. red .. "██" .. black .. "██ ",
    " " .. black .. "██" .. red .. bold_on .. "████████" .. white .. "██" .. bold_off .. black .. "██" .. red .. bold_on .. "████" .. bold_off .. "██" .. black .. "██        ██" .. red .. "██" .. yellow .. "██" .. bold_on .. "██" .. bold_off .. red .. "██" .. black .. "██ ",
    " " .. black .. "██" .. red .. bold_on .. "████████" .. bold_off .. black .. "████" .. red .. bold_on .. "██" .. bold_off .. "██████" .. black .. "██      ██" .. red .. "██" .. yellow .. bold_on .. "████" .. bold_off .. red .. "██" .. black .. "██ ",
    " " .. black .. "██" .. red .. bold_on .. "████████" .. bold_off .. black .. "████" .. red .. bold_on .. "██" .. bold_off .. "██████" .. black .. "██        ██" .. yellow .. bold_on .. "██" .. bold_off .. black .. "████   ",
    "   " .. black .. "██" .. red .. "██" .. bold_on .. "████████" .. bold_off .. "██████████" .. black .. "██      ██" .. red .. bold_on .. "██" .. bold_off .. black .. "██     ",
    "     " .. black .. "████" .. red .. "██████████████████" .. black .. "██  ██" .. red .. bold_on .. "████" .. bold_off .. black .. "██     ",
    "         " .. black .. "██████" .. red .. "████" .. black .. "██" .. red .. "██████" .. black .. "████" .. red .. "██" .. bold_on .. "██" .. bold_off .. black .. "██       ",
    "           " .. black .. "██" .. yellow .. bold_on .. "████" .. bold_off .. black .. "██" .. red .. bold_on .. "████" .. bold_off .. red .. "██████" .. black .. "██" .. red .. "██" .. bold_on .. "██" .. bold_off .. black .. "██       ",
    "           " .. black .. "██" .. yellow .. bold_on .. "██████" .. bold_off .. black .. "████" .. red .. "██████" .. black .. "██" .. red .. "██" .. black .. "██         ",
    "         " .. black .. "██" .. white .. bold_on .. "██" .. bold_off .. black .. "██" .. yellow .. bold_on .. "██████" .. bold_off .. red .. "████████" .. black .. "████           ",
    "           " .. black .. "██████" .. yellow .. "████" .. red .. "██████" .. black .. "████             ",
    "                 " .. black .. "██████" .. red .. "██" .. black .. "████               ",
    "                   " .. black .. "██" .. white .. bold_on .. "██" .. bold_off .. red .. "██" .. white .. bold_on .. "██" .. bold_off .. black .. "██               ",
    "                     " .. black .. "██████        ",
    reset,
  }
end

return art
