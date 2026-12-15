--!strict
local Layers = require(script.Parent.Config.Layers)
local Flight = { destinationTime = 6 }
type Plan = { apogee: number, tUp: number, jumpAt: number? }
function Flight.apogee(power: number, quality: number, force: number?)
	return (1 + 0.125 * math.log(1 + (force or 0) / 50)) * 420 * 1.28 ^ (power - 1) * (0.6 + 0.4 * quality)
end
function Flight.ascentTime(apogee: number)
	return math.min(30, 8 + 4.5 * math.log(1 + apogee / 150))
end
function Flight.landingTime(plan: Plan)
	return plan.tUp + 7.45
end
function Flight.destination(peak: number)
	for i = #Layers, 1, -1 do
		local floorY = Layers[i].startY
		if peak >= floorY then
			return math.max(floorY, peak - math.clamp(peak * 0.45, 110, 700)), i
		end
	end
	error("Altitude négative")
end
function Flight.altitudeAt(plan: Plan, t: number)
	-- 600 ms à un quart de vitesse après le sommet.
	local dt = t - plan.tUp
	dt -= math.clamp(dt, 0, 0.6) * 0.75
	local peak = plan.apogee
	if plan.jumpAt then
		peak *= 1 + 0.08 * math.clamp((t - plan.jumpAt) / 1.2, 0, 1)
	end
	if dt <= 0 then
		return peak * (1 - math.clamp(dt / plan.tUp, -1, 0) ^ 2)
	end
	local u = math.clamp(dt / 7, 0, 1)
	return peak + (Flight.destination(peak) - peak) * u * u * (3 - 2 * u)
end
function Flight.chargeQuality(elapsed: number)
	local q = 1 - math.abs(elapsed % 1.6 / 0.8 - 1)
	return if q >= 0.85 then 1 else q
end
return Flight
