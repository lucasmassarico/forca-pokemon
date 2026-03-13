local text = require("src.utils.text")
local terminal = require("src.ui.terminal")

local input = {}

function input.read_guess(prompt)
  io.write(prompt or "Digite 1 letra (a-z): ")

  local line = io.read()
  if line == nil then
    return nil, "eof"
  end

  line = text.trim(line):lower()

  if #line == 0 then
    return nil, "Entrada inválida: digite apenas 1 letra."
  end

  if not line:match("^[a-z]$") then
    return nil, "Entrada inválida: use apenas letras a-z."
  end

  return line, nil
end

function input.start_windows_key_reader()
  if not terminal.is_windows() then
    return nil
  end

  local command = [[powershell -NoProfile -Command "$OutputEncoding=[Console]::OutputEncoding=[System.Text.UTF8Encoding]::UTF8; try { $Host.UI.RawUI.FlushInputBuffer(); while($true){ $k = $Host.UI.RawUI.ReadKey('NoEcho,IncludeKeyDown'); $vk = $k.VirtualKeyCode; if($vk -eq 38){ [Console]::Out.WriteLine('up'); [Console]::Out.Flush() } elseif($vk -eq 40){ [Console]::Out.WriteLine('down'); [Console]::Out.Flush() } elseif($vk -eq 13 -or $vk -eq 32 -or $vk -eq 69){ [Console]::Out.WriteLine('enter'); [Console]::Out.Flush(); break } elseif($vk -eq 27){ [Console]::Out.WriteLine('quit'); [Console]::Out.Flush(); break } elseif($vk -eq 49){ [Console]::Out.WriteLine('1'); [Console]::Out.Flush(); break } elseif($vk -eq 50){ [Console]::Out.WriteLine('2'); [Console]::Out.Flush(); break } elseif($vk -eq 51){ [Console]::Out.WriteLine('3'); [Console]::Out.Flush(); break } } } catch { [Console]::Out.WriteLine('quit'); [Console]::Out.Flush() }"]]

  return io.popen(command, "r")
end

function input.read_menu_key(key_reader)
  if not key_reader then
    return "other"
  end

  local raw = key_reader:read("*l")
  if not raw then
    return "quit"
  end

  local key = text.trim(raw):lower()

  if key == "up" or key == "down" or key == "enter" or key == "quit" or key == "1" or key == "2" or key == "3" then
    return key
  end

  return "other"
end

return input