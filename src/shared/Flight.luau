--!strict
local Flight = {}
type Plan = { apogee: number, tUp: number }
function Flight.apogee(power: number, quality: number, force: number?)
	return (1 + 0.125 * math.log(1 + (force or 0) / 50)) * 420 * 1.28 ^ (power - 1) * (0.6 + 0.4 * quality)
end
function Flight.ascentTime(apogee: number)
	return 4 + 3.2 * math.log(1 + apogee / 150)
end
function Flight.totalTime(plan: Plan)
	return plan.tUp + 4.95
end
function Flight.altitudeAt(plan: Plan, t: number)
	-- 600 ms à un quart de vitesse après le sommet.
	local dt = t - plan.tUp
	dt -= math.clamp(dt, 0, 0.6) * 0.75
	if dt <= 0 then
		return plan.apogee * (1 - math.clamp(dt / plan.tUp, -1, 0) ^ 2)
	end
	local chute = math.min(60, plan.apogee * 0.2)
	if dt < 2.5 then
		return plan.apogee - (plan.apogee - chute) * (dt / 2.5) ^ 2
	end
	return chute * math.clamp(1 - (dt - 2.5) / 2, 0, 1)
end
function Flight.chargeQuality(elapsed: number)
	local q = 1 - math.abs(elapsed % 1.6 / 0.8 - 1)
	return if q >= 0.85 then 1 else q
end
return Flight
