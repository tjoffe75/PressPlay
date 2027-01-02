local _, ns = ...

-- The settings, on the page "Look": the theme, and making one of your own from two colors. While they are picked, everything
-- on the screen has them. They are only saved with Create or Save.
local Widgets, Style, Copy, DB, Themes = ns.Widgets, ns.Style, ns.Copy, ns.DB, ns.Themes
local Page = ns.Settings.Page
local own = Themes.own
local draft = {} -- the two colors, while a theme is made or changed

local function use(id)
  DB.ui.theme = id
  Page.Changed(true)
end

local function rows(sheet, update)
  local function row(text, part)
    return { text = text, control = function(card)
      -- It shows the color as it will be, also when the one picked was too bright or too dark.
      return Page.Named(sheet, Widgets.ColorButton(card, 64, function() return Themes.Colors(draft)[part] end, function(color)
        draft[part] = color
        Style.UseTheme(draft)
        update()
      end), text)
    end }
  end
  return { row(Copy.themeBack, "panel"), row(Copy.themeAccent, "accent") }
end

-- "My theme", or "My theme 2" and so on when there is one.
local function suggest()
  local name, n = Copy.themeMine, 1
  while not own.IsFree(name) do
    n = n + 1
    name = Copy.themeMine .. " " .. n
  end
  return name
end

-- Gives back where the next part of the page begins.
function Page.Theme(f, y)
  return Page.Chooser(f, y, {
    label = Copy.theme, list = own, get = Themes.Id, set = use, rows = rows, suggest = suggest, colors = Themes.Colors,
    words = { new = Copy.themeNew, change = Copy.themeChange, taken = Copy.themeTaken, full = Copy.full,
      stays = Copy.themeStays, help = Copy.themeHelp },
    hint = function() return Copy.themeHint end,
    -- A new one begins with the colors on the screen.
    open = function()
      local now = Themes.Colors(Themes.Id())
      draft.panel, draft.accent = now.panel, now.accent
    end,
    save = function(id, name)
      if id then
        own.Rename(id, name)
        local theme = own.Find(id)
        theme.panel, theme.accent = draft.panel, draft.accent
      end
      use(id or own.Add(name, { panel = draft.panel, accent = draft.accent }))
    end,
    delete = function(id)
      own.Delete(id)
      use(Themes.Id())
    end,
    closed = function() Style.UseTheme(DB.ui.theme) end, -- without what was only tried
  })
end
