local Slider = {}
Slider.__index = Slider

local RGB = require("RGB")

function Slider.new (x, y, options)
    local instance = {}
    local instance = setmetatable({}, Slider)

    instance.x = x or 10
    instance.y = y or 10

    local options = options or {}

    instance.h = options.height or 16
    instance.w = options.width or 160
    instance.minValue = options.minValue or 0
    instance.maxValue = options.maxValue or 255
    instance.currentValue = options.currentValue or 128


    instance.label = options.label or ""
    instance.floatingPoint = options.floatingPoint or false
    instance.steps = options.steps or 1
    instance.lineColor = options.lineColor or RGB.color(255, 255, 255)
    instance.labelColor = options.labelColor or RGB.color(255, 255, 255)
    instance.handleColor = options.handleColor or RGB.color(255, 255, 128)
    instance.shadowColor = options.shadowColor or RGB.color(0, 0, 0)

    instance.handleWidth = options.handleWidth or 4
    instance.handleHeight = options.handleHeight or 12

    instance:updateDrawCoords()

    return instance
end

function Slider:updateDrawCoords()
    -- measure the number labels (always using max)
    self.maxLabelWidth, self.maxLabelHeight = usagi.measure_text(tostring(self.maxValue))
    self.minLabelWidth, self.minLabelHeight = usagi.measure_text(string.format("%s%d", self.label, self.minValue))
    self.leftLabelX = self.x
    self.rightLabelX = self.x + self.w - (self.maxLabelWidth * 2)
    self.labelY = self.y + ((self.h - self.maxLabelHeight) / 2)

    -- the line will inset by the labels
    -- the line will start right after the left label and end right before right label
    -- the line y will always be in the middle
    self.lineY = self.y + (self.h / 2)
    self.lineStartX = self.x + (self.minLabelWidth) + 2
    self.lineEndX = self.x + self.w - (self.maxLabelWidth * 2) - 2

    self:updateHandleCoords()
end

-- handle coordinates will update more frequently, so separating them
function Slider:updateHandleCoords()

    -- figure out distance between min and max
    local valueWidth = (self.maxValue - self.minValue)
    local valuePct = (self.currentValue - self.minValue) / valueWidth

    -- figure out line width
    local lineWidth = (self.lineEndX - self.lineStartX)
    local linePct = valuePct * lineWidth

    self.handleCenterX = self.lineStartX + linePct
    self.handleCenterY = self.y + (self.h / 2)

    self.handleX = self.handleCenterX - (self.handleWidth / 2)
    self.handleY = self.handleCenterY - (self.handleHeight / 2)

    local labelWidth, labelHeight = usagi.measure_text(tostring(self.currentValue))
    self.handleLabelX = self.handleCenterX - (labelWidth / 2)
    self.handleLabelY = self.handleY - labelHeight - 2
end

-- true if (mx, my) is on the handle, with a little padding so the
-- thin handle is easy to grab
function Slider:handleContains(mx, my)
    local pad = 2
    return mx >= self.handleX - pad and mx <= self.handleX + self.handleWidth + pad
       and my >= self.handleY - pad and my <= self.handleY + self.handleHeight + pad
end

-- set the value from an x position along the line, snapped to steps
function Slider:setValueFromX(px)
    local t = (px - self.lineStartX) / (self.lineEndX - self.lineStartX)
    t = math.max(0, math.min(1, t))

    local raw = self.minValue + t * (self.maxValue - self.minValue)
    local stepCount = math.floor((raw - self.minValue) / self.steps + 0.5)
    self:setValue(self.minValue + stepCount * self.steps)
end

-- mouse dragging of the handle; returns true while being dragged
function Slider:update(dt)
    local mx, my = input.mouse()

    if input.mouse_pressed(input.MOUSE_LEFT) and self:handleContains(mx, my) then
        self.dragging = true
        -- remember where on the handle it was grabbed so it doesn't jump
        self.dragOffset = mx - self.handleCenterX
    end

    if self.dragging then
        if input.mouse_held(input.MOUSE_LEFT) then
            self:setValueFromX(mx - self.dragOffset)
        else
            self.dragging = false
        end
    end

    return self.dragging
end

function Slider:setValue(val)
    if val <= self.minValue then
        val = self.minValue
    end

    if val >= self.maxValue then
        val = self.maxValue
    end

    self.currentValue = val

    self:updateHandleCoords()
end

function Slider:getValue(val)
    return self.currentValue
end

function Slider:incrementValue(delta)
    self:setValue(self.currentValue + delta)
end

-- draw the slider
function Slider:draw()
    -- draw in parts

    -- draw line and line shadow
    gfx.line(self.lineStartX + 1, self.lineY + 1, self.lineEndX + 1, self.lineY + 1, self.shadowColor)
    gfx.line(self.lineStartX, self.lineY, self.lineEndX, self.lineY, self.lineColor)
   
    -- draw the labels
    gfx.text(string.format("%s%d",self.label, self.minValue), self.leftLabelX + 1, self.labelY + 1, self.shadowColor)
    gfx.text(string.format("%s%d",self.label, self.minValue), self.leftLabelX, self.labelY, self.labelColor)

    gfx.text(string.format("%00d",self.maxValue), self.rightLabelX + 1, self.labelY + 1, self.shadowColor)
    gfx.text(string.format("%00d",self.maxValue), self.rightLabelX, self.labelY, self.labelColor)

    -- draw the handle
    gfx.rect_fill(self.handleX + 1, self.handleY + 1, self.handleWidth, self.handleHeight, self.shadowColor)
    gfx.rect_fill(self.handleX, self.handleY, self.handleWidth, self.handleHeight, self.handleColor)

    -- handle label
    gfx.text(tostring(self.currentValue), self.handleLabelX + 1, self.handleLabelY + 1, self.shadowColor)
    gfx.text(tostring(self.currentValue), self.handleLabelX, self.handleLabelY, self.handleColor)
end

-- draw a small triangle on each side of the slider pointing inward,
-- used to mark the selected slider
function Slider:drawSelector()
    local cy = math.floor(self.lineY)

    local function tri(tipX, baseX)
        gfx.tri_fill(tipX + 1, cy + 1, baseX + 1, cy - 4 + 1, baseX + 1, cy + 4 + 1, self.shadowColor)
        gfx.tri_fill(tipX, cy, baseX, cy - 4, baseX, cy + 4, self.labelColor)
    end

    -- right side, pointing left
    local rightTipX = math.floor(self.rightLabelX + self.maxLabelWidth + 4)
    tri(rightTipX, rightTipX + 5)

    -- left side, pointing right
    local leftTipX = math.floor(self.leftLabelX - 4)
    tri(leftTipX, leftTipX - 5)
end




return Slider