local M = {}

---@class EdnaInstruction
---@field finder string
---@field action string
---@field args any[]
---@field negated boolean

---@param edna_str string
---@return EdnaInstruction[]
function M.parse(edna_str)
  local instructions = {}
  if not edna_str or edna_str == '' then
    return instructions
  end

  -- Simple regex-based parser
  -- Tokenize by space, but handle arguments in parentheses
  local tokens = {}
  local current_token = ""
  local in_parens = 0

  for i = 1, #edna_str do
    local char = edna_str:sub(i, i)
    if char == '(' then
      in_parens = in_parens + 1
      current_token = current_token .. char
    elseif char == ')' then
      in_parens = in_parens - 1
      current_token = current_token .. char
    elseif char == ' ' and in_parens == 0 then
      if current_token ~= "" then
        table.insert(tokens, current_token)
        current_token = ""
      end
    else
      current_token = current_token .. char
    end
  end
  if current_token ~= "" then
    table.insert(tokens, current_token)
  end

  -- Edna syntax: FINDER ACTION [FINDER ACTION ...]
  -- We'll group them into pairs.
  for i = 1, #tokens, 2 do
    local finder_token = tokens[i]
    local action_token = tokens[i+1]

    if finder_token and action_token then
      local finder_name, finder_args = finder_token:match("^([%w%-]+)%((.*)%)$")
      if not finder_name then
        finder_name = finder_token
        finder_args = ""
      end

      local negated = action_token:sub(1, 1) == '!'
      local action_part = negated and action_token:sub(2) or action_token
      local action_name, action_args = action_part:match("^([%w%!%-]+)%((.*)%)$")
      if not action_name then
        action_name = action_part
        action_args = ""
      end

      -- Split args by comma
      local function split_args(args_str)
        local args = {}
        for arg in args_str:gmatch("([^,]+)") do
          table.insert(args, vim.trim(arg))
        end
        return args
      end

      table.insert(instructions, {
        finder = finder_name,
        finder_args = split_args(finder_args),
        action = action_name,
        action_args = split_args(action_args),
        negated = negated
      })
    end
  end

  return instructions
end

return M
