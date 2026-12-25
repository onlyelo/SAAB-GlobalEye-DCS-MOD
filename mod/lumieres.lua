-- Fichier généré par outils/generer_cockpit.mjs : ne pas modifier à la main.
GLOBALEYE_LUMIERES = {
	typename = "collection",
	lights = {
		[WOLALIGHT_NAVLIGHTS] = {
			typename = "collection",
			lights = {
				{typename = "argumentlight", argument = 190}, -- feu rouge gauche
				{typename = "argumentlight", argument = 191}, -- feu vert droit
				{typename = "argumentlight", argument = 192}, -- feux blancs arrière
			}
		},
		[WOLALIGHT_STROBES] = {
			typename = "collection",
			lights = {
				{typename = "argnatostrobelight", argument = 193, period = 1.15}, -- anticollision
				{typename = "argnatostrobelight", argument = 204, period = 1.3}, -- feux à éclats
			}
		},
		[WOLALIGHT_LANDING_LIGHTS] = {
			typename = "collection",
			lights = {
				{typename = "argumentlight", argument = 208}, -- phares atterrissage gauches
				{typename = "argumentlight", argument = 1708}, -- phares atterrissage droits
				{typename = "argumentlight", argument = 1709}, -- phares du train avant
			}
		},
		[WOLALIGHT_TAXI_LIGHTS] = {
			typename = "collection",
			lights = {
				{typename = "argumentlight", argument = 209}, -- phares de roulage
			}
		},
		[WOLALIGHT_FORMATION_LIGHTS] = {
			typename = "collection",
			lights = {
				{typename = "argumentlight", argument = 200}, -- bandes de formation
			}
		},
		[WOLALIGHT_AUX_LIGHTS] = {
			typename = "collection",
			lights = {
				{typename = "argumentlight", argument = 1712}, -- projecteurs d'aile
				{typename = "argumentlight", argument = 1713}, -- projecteurs de dérive
			}
		},
		[WOLALIGHT_CABIN_NIGHT] = {
			typename = "collection",
			lights = {
				{typename = "argumentlight", argument = 1710}, -- éclairage cabine
				{typename = "argumentlight", argument = 1711}, -- lampes des consoles
			}
		},
	}
}
