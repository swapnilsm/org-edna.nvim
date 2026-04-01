local M = {}
local parser = require('org-edna.parser')
local finders = require('org-edna.finders')
local actions = require('org-edna.actions')
local conditions = require('org-edna.conditions')

local metadata = {
  finders = {
    'self', 'parent', 'children', 'siblings', 'next-sibling', 'previous-sibling', 'ids'
  },
  actions = {
    'todo!', 'property!', 'tag!', 'deadline!', 'scheduled!'
  },
  conditions = {
    'todo', 'done', 'property'
  }
}

function M.setup()
  local org = require('orgmode').instance()
  if not org then
    -- Wait for orgmode to be initialized
    vim.api.nvim_create_autocmd('User', {
      pattern = 'OrgmodeInit',
      callback = function()
        M.setup()
      end
    })
    return
  end

  M._setup_listeners(org)
  M._setup_blockers(org)
end

function M._setup_listeners(org)
  local EventManager = require('orgmode.events')
  EventManager.listen(EventManager.event.TodoChanged, function(event)
    -- Only trigger when it changed to a DONE state and it wasn't already DONE
    if not event.headline:is_done() or event.was_done then
      return
    end

    local headline = event.headline
    local trigger_str = headline:get_property('trigger')
    if not trigger_str or trigger_str == '' then
      return
    end

    local instructions = parser.parse(trigger_str)
    for _, instr in ipairs(instructions) do
      local finder_name = instr.finder:gsub("-", "_")
      local finder_func = finders[finder_name]
      local action_name = instr.action:gsub("!", "_bang")
      local action_func = actions[action_name]
      if finder_func and action_func then
        local targets = finder_func(headline, instr.finder_args)
        action_func(headline, targets, instr.action_args, instr.negated)
      end
    end
  end)
end

function M._setup_blockers(org)
  local mappings = org.org_mappings
  local original_next = mappings.todo_next_state
  local original_prev = mappings.todo_prev_state

  local function check_blockers()
    local ok_headline, headline = pcall(function() return org.files:get_closest_headline() end)
    if not ok_headline or not headline then
      return true
    end
    local blocker_str = headline:get_property('blocker')
    if not blocker_str or blocker_str == '' then
      return true
    end

    local instructions = parser.parse(blocker_str)
    for _, instr in ipairs(instructions) do
      local finder_name = instr.finder:gsub("-", "_")
      local finder_func = finders[finder_name]
      local condition_name = instr.action:gsub("-", "_")
      local condition_func = conditions[condition_name] -- In blockers, actions are conditions
      if finder_func and condition_func then
        local targets = finder_func(headline, instr.finder_args)
        local ok = condition_func(targets, instr.action_args)
        if instr.negated then
          ok = not ok
        end
        if not ok then
          vim.notify('Blocked by: ' .. blocker_str, vim.log.levels.ERROR)
          return false
        end
      end
    end
    return true
  end

  mappings.todo_next_state = function(self, ...)
    if check_blockers() then
      return original_next(self, ...)
    end
  end

  mappings.todo_prev_state = function(self, ...)
    if check_blockers() then
      return original_prev(self, ...)
    end
  end
end

function M.interactive_trigger()
  local org = require('orgmode').instance()
  if not org then return end
  local headline = org.files:get_closest_headline()

  local function start_wizard()
    vim.ui.select(metadata.finders, { prompt = 'Select Finder (Esc to finish): ' }, function(finder)
      if not finder then return end
      
      local function get_action(finder_str)
        vim.ui.select(metadata.actions, { prompt = 'Select Action for ' .. finder_str .. ': ' }, function(action)
          if not action then return end
          
          local function finalize(action_str)
            local instruction = finder_str .. ' ' .. action_str
            -- Get local property only (don't search parents)
            local current = headline:get_property('trigger', false)
            local new_val = (current and current ~= '') and (current .. ' ' .. instruction) or instruction
            headline:set_property('TRIGGER', new_val)
            vim.notify('Added TRIGGER: ' .. instruction)
            -- Loop back for more
            start_wizard()
          end

          if action == 'todo!' then
            vim.ui.input({ prompt = 'Todo State (e.g. DONE): ' }, function(state)
              if state then finalize('todo!(' .. state .. ')') end
            end)
          elseif action == 'property!' then
            vim.ui.input({ prompt = 'Property Name: ' }, function(name)
              if not name then return end
              vim.ui.input({ prompt = 'Property Value: ' }, function(val)
                if val then finalize('property!(' .. name .. ',' .. val .. ')') end
              end)
            end)
          elseif action == 'tag!' then
            vim.ui.input({ prompt = 'Tag Name: ' }, function(tag)
              if tag then finalize('tag!(' .. tag .. ')') end
            end)
          elseif action == 'deadline!' or action == 'scheduled!' then
            vim.ui.input({ prompt = 'Date or "cp" to copy: ', default = 'cp' }, function(val)
              if val then finalize(action .. '(' .. val .. ')') end
            end)
          else
            finalize(action)
          end
        end)
      end

      if finder == 'ids' then
        vim.ui.input({ prompt = 'IDs (comma separated): ' }, function(ids)
          if ids then get_action('ids(' .. ids .. ')') end
        end)
      else
        get_action(finder)
      end
    end)
  end

  start_wizard()
end

function M.interactive_blocker()
  local org = require('orgmode').instance()
  if not org then return end
  local headline = org.files:get_closest_headline()

  local function start_wizard()
    vim.ui.select(metadata.finders, { prompt = 'Select Finder (Esc to finish): ' }, function(finder)
      if not finder then return end
      
      local function get_condition(finder_str)
        vim.ui.select(metadata.conditions, { prompt = 'Select Condition for ' .. finder_str .. ': ' }, function(condition)
          if not condition then return end
          
          vim.ui.select({'No', 'Yes'}, { prompt = 'Negate condition (!)?' }, function(negate)
            local prefix = (negate == 'Yes') and '!' or ''
            
            local function finalize(cond_str)
              local instruction = finder_str .. ' ' .. prefix .. cond_str
              -- Get local property only
              local current = headline:get_property('blocker', false)
              local new_val = (current and current ~= '') and (current .. ' ' .. instruction) or instruction
              headline:set_property('BLOCKER', new_val)
              vim.notify('Added BLOCKER: ' .. instruction)
              -- Loop back for more
              start_wizard()
            end

            if condition == 'todo' then
              vim.ui.input({ prompt = 'Todo State: ' }, function(state)
                if state then finalize('todo(' .. state .. ')') end
              end)
            elseif condition == 'property' then
              vim.ui.input({ prompt = 'Property Name: ' }, function(name)
                if not name then return end
                vim.ui.input({ prompt = 'Property Value: ' }, function(val)
                  if val then finalize('property(' .. name .. ',' .. val .. ')') end
                end)
              end)
            else
              finalize(condition)
            end
          end)
        end)
      end

      if finder == 'ids' then
        vim.ui.input({ prompt = 'IDs (comma separated): ' }, function(ids)
          if ids then get_condition('ids(' .. ids .. ')') end
        end)
      else
        get_condition(finder)
      end
    end)
  end

  start_wizard()
end

return M
