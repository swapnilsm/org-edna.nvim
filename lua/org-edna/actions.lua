local M = {}

function M.todo_bang(source, headlines, args)
  local state = args[1]
  if not state then return end
  for _, h in ipairs(headlines) do
    h:set_todo(state)
  end
end

function M.property_bang(source, headlines, args)
  local name = args[1]
  local value = args[2]
  if not name or not value then return end
  for _, h in ipairs(headlines) do
    h:set_property(name, value)
  end
end

function M.tag_bang(source, headlines, args, negated)
  local tag = args[1]
  if not tag then return end
  for _, h in ipairs(headlines) do
    local tags = h:get_own_tags()
    local has_tag = vim.tbl_contains(tags, tag)
    if negated then
      if has_tag then
        h:toggle_tag(tag)
      end
    else
      if not has_tag then
        h:toggle_tag(tag)
      end
    end
  end
end

function M.deadline_bang(source, headlines, args)
  local val = args[1]
  if not val then return end
  local date
  if val == 'cp' then
    date = source:get_deadline_date()
  else
    -- TODO: parse date string into OrgDate
    -- For now only support 'cp'
    return
  end
  if not date then return end
  for _, h in ipairs(headlines) do
    h:set_deadline_date(date)
  end
end

function M.scheduled_bang(source, headlines, args)
  local val = args[1]
  if not val then return end
  local date
  if val == 'cp' then
    date = source:get_scheduled_date()
  else
    -- TODO: parse date string into OrgDate
    return
  end
  if not date then return end
  for _, h in ipairs(headlines) do
    h:set_scheduled_date(date)
  end
end

return M
