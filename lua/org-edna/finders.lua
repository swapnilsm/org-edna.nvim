local M = {}

function M.self(headline)
  return { headline }
end

function M.parent(headline)
  local parent = headline:get_parent_headline()
  return parent and { parent } or {}
end

function M.children(headline)
  return headline:get_child_headlines()
end

function M.siblings(headline)
  local parent = headline:get_parent_headline()
  if not parent then
    -- Top level headlines, need to get from file
    local all_headlines = headline.file:get_headlines()
    local siblings = {}
    for _, h in ipairs(all_headlines) do
      if h:get_level() == headline:get_level() and h.headline:id() ~= headline.headline:id() then
        table.insert(siblings, h)
      end
    end
    return siblings
  end
  local all_children = parent:get_child_headlines()
  local siblings = {}
  for _, h in ipairs(all_children) do
    if h.headline:id() ~= headline.headline:id() then
      table.insert(siblings, h)
    end
  end
  return siblings
end

function M.next_sibling(headline)
  local next_h = headline:get_next_headline_same_level()
  return next_h and { next_h } or {}
end

function M.previous_sibling(headline)
  local prev_h = headline:get_prev_headline_same_level()
  return prev_h and { prev_h } or {}
end

function M.ids(headline, ids)
  local org = require('orgmode').instance()
  local all_headlines = org.files:get_all_headlines()
  local found = {}
  local id_map = {}
  for _, id in ipairs(ids) do
    id_map[id] = true
  end

  for _, h in ipairs(all_headlines) do
    local id = h:get_property('id')
    if id and id_map[id] then
      table.insert(found, h)
    end
  end
  return found
end

return M
