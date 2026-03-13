local text = {}

function text.trim(value)
  return (tostring(value or ""):gsub("^%s+", ""):gsub("%s+$", ""))
end

function text.spaced(value)
  local content = tostring(value or "")
  return content:gsub(".", "%0 "):gsub("%s+$", "")
end

return text