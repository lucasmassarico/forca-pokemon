local text = require("src.utils.text")

local terminal = {}

function terminal.is_windows()
  return package.config:sub(1, 1) == "\\"
end

function terminal.setup_utf8()
  if terminal.is_windows() then
    os.execute("chcp 65001 > nul")
  end
end

function terminal.clear()
  if terminal.is_windows() then
    os.execute("cls")
  else
    os.execute("clear")
  end
end

function terminal.clear_fast()
  if terminal.is_windows() then
    os.execute("cls")
  else
    io.write("\27[2J\27[H")
    io.flush()
  end
end

local function read_command_output(command)
  local pipe = io.popen(command)
  if not pipe then
    return nil
  end

  local output = pipe:read("*a")
  pipe:close()

  if not output then
    return nil
  end

  return text.trim(output)
end

function terminal.get_terminal_size()
  if terminal.is_windows() then
    local raw = read_command_output("mode con")

    if raw then
      local columns = raw:match("[Cc]olumns:%s*(%d+)") or raw:match("[Cc]olunas:%s*(%d+)")
      local rows = raw:match("[Ll]ines:%s*(%d+)") or raw:match("[Ll]inhas:%s*(%d+)")

      if columns and rows then
        return tonumber(columns), tonumber(rows)
      end
    end
  else
    local raw = read_command_output([[sh -lc 'printf "%s,%s" "$(tput cols 2>/dev/null || echo 80)" "$(tput lines 2>/dev/null || echo 24)"']])

    if raw then
      local columns, rows = raw:match("(%d+)%s*,%s*(%d+)")
      if columns and rows then
        return tonumber(columns), tonumber(rows)
      end
    end
  end

  return 80, 24
end

function terminal.visible_len(line)
  local clean = tostring(line or ""):gsub("\27%[[0-9;]*m", "")

  if _G.utf8 and utf8.len then
    local ok, length = pcall(utf8.len, clean)
    if ok and length then
      return length
    end
  end

  return #clean
end

function terminal.max_visible_len(lines)
  local max_length = 0

  for _, line in ipairs(lines) do
    local length = terminal.visible_len(line)
    if length > max_length then
      max_length = length
    end
  end

  return max_length
end

local function left_padding(lines, total_width)
  local padding = math.floor((total_width - terminal.max_visible_len(lines)) / 2)

  if padding < 0 then
    padding = 0
  end

  return padding
end

function terminal.center_inside_width(line, width)
  local length = terminal.visible_len(line)
  local padding = math.floor((width - length) / 2)

  if padding < 0 then
    padding = 0
  end

  return string.rep(" ", padding) .. line
end

local function render(lines, return_padding)
  local columns, rows = terminal.get_terminal_size()
  terminal.clear_fast()

  local top_padding = math.floor((rows - #lines) / 2)
  if top_padding < 0 then
    top_padding = 0
  end

  if top_padding > 0 then
    io.write(string.rep("\n", top_padding))
  end

  local pad = string.rep(" ", left_padding(lines, columns))

  for _, line in ipairs(lines) do
    print(pad .. line)
  end

  if return_padding then
    return pad
  end
end

function terminal.render_centered(lines)
  render(lines, false)
end

function terminal.render_centered_with_pad(lines)
  return render(lines, true)
end

return terminal