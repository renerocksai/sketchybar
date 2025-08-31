local colors = require("colors")
local icons = require("icons")
local settings = require("settings")
local app_icons = require("helpers.app_icons")

-- small helper function for parsing aerospace output below
local function parse_string_to_table(s)
  local result = {}
  for line in s:gmatch("([^\n]+)") do
    table.insert(result, line)
  end
  return result
end

-- initially, we synchronously populate the workspace list
local file = io.popen("aerospace list-workspaces --all")
local result = file:read("*a")
file:close()

local spaces = {}  -- our 'global' spaces table

local workspaces = parse_string_to_table(result)
for _, workspace_id in ipairs(workspaces) do
  local space = sbar.add("item", "space." .. workspace_id, {
    icon = {
      font = { family = settings.font.numbers },
      string = workspace_id,
      padding_left = 15,
      padding_right = 8,
      color = colors.white,
      highlight_color = colors.red,
    },
    label = {
      padding_right = 20,
      color = colors.grey,
      highlight_color = colors.white,
      font = "sketchybar-app-font:Regular:16.0",
      y_offset = -1,
    },
    padding_left = 1,
    padding_right = 1,
    background = {
      color = colors.bg1,
      border_width = 1,
      height = 26,
      border_color = colors.black,
    },
    popup = { background = { border_width = 5, border_color = colors.black } }
  })

  spaces[workspace_id] = space

  -- Single item bracket for space items to achieve double border on highlight
  local space_bracket = sbar.add("bracket", { space.name }, {
    background = {
      color = colors.transparent,
      border_color = colors.bg2,
      height = 28,
      border_width = 2
    }
  })

  -- Padding space
  sbar.add("item", "space.padding." .. workspace_id, {
    width = settings.group_paddings,
  })

  local space_popup = sbar.add("item", {
    position = "popup." .. space.name,
    padding_left= 5,
    padding_right= 0,
    background = {
      drawing = true,
      image = { corner_radius = 9, scale = 0.2 }
    }
  })

  space:subscribe("aerospace_workspace_change", function(env)
    local selected = env.FOCUSED_WORKSPACE == workspace_id
    space:set({
      icon = { highlight = selected, },
      label = { highlight = selected },
      background = { border_color = selected and colors.white or colors.bg2 }
    })
  end)

  space:subscribe("mouse.clicked", function(env)
    if env.BUTTON == "other" then
      space_popup:set({ background = { image = "space." .. workspace_id } })
      space:set({ popup = { drawing = "toggle" } })
    else
      sbar.exec("aerospace workspace " .. workspace_id)
    end
  end)

  space:subscribe("mouse.exited", function(_)
    space:set({ popup = { drawing = false } })
  end)
end

local spaces_indicator = sbar.add("item", {
  padding_left = -3,
  padding_right = 0,
   icon = {
     padding_left = 8,
     padding_right = 9,
     color = colors.grey,
     string = icons.switch.on,
   },
   label = {
     width = 0,
     padding_left = 0,
     padding_right = 8,
     string = "Spaces",
     color = colors.bg1,
   },
   background = {
     color = colors.with_alpha(colors.grey, 0.0),
     border_color = colors.with_alpha(colors.bg1, 0.0),
   }
})

spaces_indicator:subscribe("swap_menus_and_spaces", function(env)
  local currently_on = spaces_indicator:query().icon.value == icons.switch.on
  spaces_indicator:set({
    icon = currently_on and icons.switch.off or icons.switch.on
  })
end)

spaces_indicator:subscribe("mouse.entered", function(env)
  sbar.animate("tanh", 30, function()
    spaces_indicator:set({
      background = {
        color = { alpha = 1.0 },
        border_color = { alpha = 1.0 },
      },
      icon = { color = colors.bg1 },
      label = { width = "dynamic" }
    })
  end)
end)

spaces_indicator:subscribe("mouse.exited", function(env)
  sbar.animate("tanh", 30, function()
    spaces_indicator:set({
      background = {
        color = { alpha = 0.0 },
        border_color = { alpha = 0.0 },
      },
      icon = { color = colors.grey },
      label = { width = 0, }
    })
  end)
end)

spaces_indicator:subscribe("mouse.clicked", function(env)
  sbar.trigger("swap_menus_and_spaces")
end)

local function populate_all_icons()
  sbar.exec("aerospace list-windows --all --format '%{workspace}|%{app-name}'", function(pop_result)
    local windows_by_space = {}

    if pop_result and pop_result ~= "" then
      for line in pop_result:gmatch("[^\n]+") do
        local parts = {}
        for part in line:gmatch("([^|]+)") do table.insert(parts, part) end
        local sid, app = parts[1], parts[2]
        if sid and app then
          if not windows_by_space[sid] then windows_by_space[sid] = {} end
          table.insert(windows_by_space[sid], app)
        end
      end
    end

    for sid, space in pairs(spaces) do
      local icon_line = ""
      if windows_by_space[sid] then
        for _, app_name in ipairs(windows_by_space[sid]) do
          local lookup = app_icons[app_name]
          local icon = (lookup == nil) and app_icons["Default"] or lookup
          icon_line = icon_line .. icon
        end
      end
      space:set({ label = icon_line })
    end
  end)
end


local watcher = sbar.add("item", {
  drawing = false,
  updates = true,
})
watcher:subscribe("update_windows", populate_all_icons)


populate_all_icons()

