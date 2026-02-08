Config = {}

-- === DÉGÂTS JOUEUR ===
Config.NoRegen = true
Config.MinCrashSpeed = 50.0

-- === MULTIPLICATEURS DE DÉGÂTS VÉHICULE ===
Config.GlobalDamageMult = 4.5    -- Augmenté (était 1.2) pour être beaucoup plus dur
Config.FrontalBonus = 3.0       -- Le choc frontal est 3 fois plus violent pour le moteur

-- === SEUILS ET SYMPTÔMES ===
Config.SymptomFuite = 700.0     -- À 70% : La voiture commence à perdre de l'essence (visuel)
Config.SymptomDirection = 500.0 -- À 50% : La direction devient lourde et tire à gauche/droite
Config.SymptomToux = 300.0      -- À 30% : Le moteur fait des bruits de ratés (backfire)
Config.LimpMode = 200.0         -- À 20% : Vitesse bridée à 30 km/h
Config.DeadEngine = 50.0        -- À 5% : Le moteur meurt définitivement