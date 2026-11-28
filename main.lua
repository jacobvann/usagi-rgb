local RGB = require("RGB")
local Slider = require("slider")

-- Hold-to-repeat with ramp up: one step on press, then steps that start
-- REPEAT_START seconds apart and speed up until, after RAMP_TIME seconds
-- of holding, there's one step every frame.
local REPEAT_START = 0.25
local RAMP_TIME = 1.0

local hold = { dir = 0, time = 0, wait = 0 }

-- Returns -1, 0, or 1: the step to apply this frame.
local function heldStep(dt)
  local dir = 0
  if input.held(input.RIGHT) then dir = dir + 1 end
  if input.held(input.LEFT) then dir = dir - 1 end

  -- new press or direction change: step right away and restart the ramp
  if dir ~= hold.dir then
    hold.dir, hold.time, hold.wait = dir, 0, REPEAT_START
    return dir
  end
  if dir == 0 then return 0 end

  hold.time = hold.time + dt
  hold.wait = hold.wait - dt
  if hold.wait > 0 then return 0 end

  -- ease the delay from REPEAT_START down to 0 (= every frame)
  local t = math.min(hold.time / RAMP_TIME, 1)
  hold.wait = REPEAT_START * (1 - t) ^ 2
  return dir
end

function _init()
  -- Live reload preserves globals across saved edits but resets locals.
  -- Stash mutable game state in a capitalized global like `State` so it
  -- survives reloads; F5 calls _init again to reset.
  State = {}

  State.sliders = {}

  State.redSlider = Slider.new(20, usagi.GAME_H - 100,  {label = "RED:   "})
  table.insert(State.sliders, 1, State.redSlider)

  State.greenSlider = Slider.new(20, usagi.GAME_H - 60, {label = "GREEN: "})
  table.insert(State.sliders, 2, State.greenSlider)

  State.blueSlider = Slider.new(20, usagi.GAME_H - 20,  {label = "BLUE:  "})
  table.insert(State.sliders, 3, State.blueSlider)

  State.currentSliderIndex = 1


end

function _update(dt)

  -- slider input is disabled while the sliders are hidden: it uses the same
  -- arrow keys and left mouse button as the camera controls

  -- up/down picks the slider (wraps around at the top and bottom)
  if input.pressed(input.UP) then
    State.currentSliderIndex = (State.currentSliderIndex - 2) % #State.sliders + 1
  elseif input.pressed(input.DOWN) then
    State.currentSliderIndex = State.currentSliderIndex % #State.sliders + 1
  end

  -- mouse dragging; the slider being dragged becomes the selected one
  for i, slider in ipairs(State.sliders) do
    if slider:update(dt) then
      State.currentSliderIndex = i
    end
  end

  local step = heldStep(dt)
  if step ~= 0 then
    State.sliders[State.currentSliderIndex]:incrementValue(step)
  end

end

function _draw(dt)

  local index = RGB.color(State.redSlider:getValue(), State.greenSlider:getValue(), State.blueSlider:getValue())

  gfx.clear(index)

  gfx.text(string.format("Hello, Usagi!  Color index: %d", index), 11, 11, RGB.COLOR_BLACK)
  gfx.text(string.format("Hello, Usagi!  Color index: %d", index), 10, 10, RGB.COLOR_WHITE)

  State.redSlider:draw()
  State.greenSlider:draw()
  State.blueSlider:draw()

  State.sliders[State.currentSliderIndex]:drawSelector()
end
