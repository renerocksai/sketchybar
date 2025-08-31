local colors = require("colors")
local settings = require("settings")
local app_icons = require("helpers.app_icons")

local color = colors.orange

local front_app = sbar.add("item", "front_app", {
  display = "active",
  icon = {
    padding_left = 15,
    padding_right = 15,
    drawing = true ,
    font = "sketchybar-app-font:Regular:16.0", -- This is the key!
    color = color,
  },
  label = {
    color = color,
    font = {
      style = settings.font.style_map["Black"],
      size = 12.0,
    },
    padding_right = 20,
  },
  updates = true,

  padding_left = 64,
  padding_right = 1,

  background = {
    color = colors.bg1,
    border_width = 2,
    height = 26,
    border_color = colors.orange,
  },

})

front_app:subscribe("front_app_switched", function(env)
  local app_name = env.INFO
  local lookup = app_icons[app_name]
  local icon = (lookup == nil) and app_icons["Default"] or lookup
  front_app:set({ label = { string = env.INFO }, icon = { string = icon } })
end)

front_app:subscribe("mouse.clicked", function(env)
  sbar.trigger("swap_menus_and_spaces")
end)
