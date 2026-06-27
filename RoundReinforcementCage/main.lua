require "MathLib"
require "RebarCurveLib"
require "RebarLib"

local params = Style.GetParameterValues()
local general = params.General
local longReinforcement = params.LongitudinalReinforcement
local transReinforcement = params.TransverseReinforcement
local diameter = general.Diameter
local height = general.Height
local numberLongRebars = longReinforcement.NumberRebars
local longRebarID = longReinforcement.RebarStyleId
local bottomEndOverhang = longReinforcement.BottomEndOverhang
local topEndOverhang = longReinforcement.TopEndOverhang
local step = transReinforcement.ReinforcementStep
local transRebarID = transReinforcement.RebarStyleId

local lengthTransverseReinforcement = height - bottomEndOverhang - topEndOverhang -
                                          MathLib.GetRebarDiameter(transRebarID)

local numberTurnsSpiral = math.floor(height / step)

local longRebarsRadius = diameter / 2 - MathLib.GetRebarRadius(longRebarID) -
                             MathLib.GetRebarDiameter(transRebarID)
local transRebarsRadius = diameter / 2 - MathLib.GetRebarRadius(transRebarID)
local vertAngle = math.pi * 2 / numberLongRebars
local vertPoint = Point3D(longRebarsRadius, 0, 0)
local rTransRebar = MathLib.GetRebarRadius(transRebarID)

-- Создаем вертикальные арматурные стержни
for i = 0, numberLongRebars - 1 do
    local point = vertPoint:Clone():Rotate(CreateZAxis3D(), vertAngle * i)
    
    -- Создаем прямую линию от точки вверх
    local curve = CreateLineSegment3D(point, point:Clone():Shift(0, 0, height))
    Style.AddRebar(longRebarID, curve)
end

-- Спиральная кривая (используем новую функцию)
local spiralRebar
if lengthTransverseReinforcement > 0 then
    -- Создаем спираль на нужную высоту
    RebarLib.SpiralRebarByHeight(
        Point3D(0, 0, bottomEndOverhang + rTransRebar),  -- точка начала
        transRebarsRadius,                                -- радиус
        step,                                             -- шаг
        lengthTransverseReinforcement,                    -- высота
        transRebarID                                      -- ID стиля
    )
end