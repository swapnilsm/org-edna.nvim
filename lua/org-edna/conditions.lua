local M = {}

function M.todo(headlines, args)
  local state = args[1]
  if not state then return true end
  for _, h in ipairs(headlines) do
    local s = h:get_todo()
    if s ~= state then
      return false
    end
  end
  return true
end

function M.done(headlines)
  for _, h in ipairs(headlines) do
    if not h:is_done() then
      return false
    end
  end
  return true
end

function M.property(headlines, args)
  local name = args[1]
  local value = args[2]
  if not name then return true end
  for _, h in ipairs(headlines) do
    local v = h:get_property(name)
    if v ~= value then
      return false
    end
  end
  return true
end

return M
