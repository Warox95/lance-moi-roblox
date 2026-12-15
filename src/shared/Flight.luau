--!strict
local Layers = require(script.Parent.Config.Layers)
-- Décollage animé, puis vol horizontal (vers +X) : hauteur (Y) et profondeur (Z), chacune dans ±lane, puis atterrissage.
local Flight = { takeoff = 2.5, destinationTime = 6, speed = 150, height = 300, lane = 36, climb = 50 }
type Plan = { apogee: number, landAt: number }
-- « apogee » = puissance totale / 10 (unité des seuils Layers.startY).
function Flight.apogee(power: number, quality: number, force: number?)
	return (1 + 0.125 * math.log(1 + (force or 0) / 50)) * 420 * 1.28 ^ (power - 1) * (0.6 + 0.4 * quality)
end
function Flight.destination(peak: number)
	local found = 5 -- toujours une planète : la Lune au minimum
	for i, layer in Layers do
		if layer.land and peak >= layer.startY then
			found = i
		end
	end
	return found
end
-- Vol total de 9 s (Lune) à 12 s (Nébuleuse).
function Flight.landingTime(level: number)
	return Flight.takeoff + 4.5 + (level - 3)
end
-- Progression affichée (atmosphères, couches passées) : monte au décollage puis défile jusqu'à la puissance.
function Flight.altitudeAt(plan: Plan, t: number)
	if t <= Flight.takeoff then
		local u = math.max(0, t) / Flight.takeoff
		return Flight.height * u * (2 - u)
	end
	local u = math.clamp((t - Flight.takeoff) / (plan.landAt - Flight.takeoff), 0, 1)
	return Flight.height + (plan.apogee - Flight.height) * u
end
function Flight.chargeQuality(elapsed: number)
	local q = 1 - math.abs(elapsed % 1.6 / 0.8 - 1)
	return if q >= 0.85 then 1 else q
end
return Flight
