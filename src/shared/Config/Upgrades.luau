--!strict
return {
	power = {
		max = 20,
		cost = function(n: number)
			return math.round(30 * 1.65 ^ (n - 1))
		end,
	},
	magnet = {
		max = 10,
		cost = function(n: number)
			return math.round(60 * 1.8 ^ n)
		end,
		radius = function(n: number)
			return 6 + 2 * n
		end,
	},
	luck = {
		max = 10,
		cost = function(n: number)
			return 150 * 2 ^ n
		end,
	},
	slots = {
		max = 16,
		cost = function(n: number)
			return math.round(100 * 2.2 ^ (n - 4))
		end,
	},
}
