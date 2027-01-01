local _, ns = ...

-- One small button for two things at once, such as food and water. A class lists them:
--   combos = { { key, name, short, use, make, of = { "water", "food" } }, .. }
--     of         the keys of the needs that go together. They must not share a cooldown
--     use, make  the words for what the two clicks do
-- It is always for the player. In a trade, the button of each thing serves the other one.
local Combos = {}
ns.Combos = Combos
local Needs = ns.Needs

-- Finds the needs it is made of, as parts = { { need, item, count, spell }, .. }. Gives back what is wrong, if anything.
function Combos.Check(combo, needs)
  if not (combo.key and combo.name and combo.short and combo.use and combo.make and combo.of) then
    return "key, name, short, use, make or of is missing"
  end
  combo.parts = {}
  for i, key in ipairs(combo.of) do
    for _, need in ipairs(needs) do
      if need.key == key and need.use then combo.parts[i] = { need = need, count = 0 } end
    end
    if not combo.parts[i] then return tostring(key) .. " is not something to use" end
  end
end

-- What is in the bags now. Gives back how many times there is enough of all.
function Combos.Read(combo)
  local enough
  for _, part in ipairs(combo.parts) do
    local item, count = Needs.InBags(part.need)
    if count then part.item, part.count = item, count end
    enough = math.min(enough or part.count, part.count)
  end
  return enough
end

-- Works out what the two clicks do, after Combos.Read, for the button and for the keys:
--   text   the macro that uses all of it. What has run out is passed over
--   spell  makes more of what there is least of. One click can only cast one
function Combos.Plan(combo)
  local lines, least = {}, nil
  combo.spell = nil
  for _, part in ipairs(combo.parts) do
    part.spell = Needs.Best(part.need.spells)
    if part.item then lines[#lines + 1] = "/use item:" .. part.item end
    if part.spell and (not least or part.count < least) then least, combo.spell = part.count, part.spell end
  end
  combo.text = #lines > 0 and table.concat(lines, "\n") or nil
end
