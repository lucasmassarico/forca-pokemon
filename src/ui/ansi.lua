local esc = string.char(27)

local ansi = {
  black = esc .. "[30m",
  red = esc .. "[31m",
  yellow = esc .. "[33m",
  white = esc .. "[37m",
  bold_on = esc .. "[1m",
  bold_off = esc .. "[22m",
  reset = esc .. "[0m",
}

return ansi