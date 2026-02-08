Config = {}

-- Paramètres généraux
Config.Locale = 'fr'
Config.DrawDistance = 10.0

-- Configuration des actions par métier
Config.Jobs = {
    ['unemployed'] = {
        label = "Sans emploi",
        actions = {}
    },
    ['mechanic'] = {
        label = "Mécano Requiem",
        actions = {
            { label = "🔧 Réparer Véhicule", value = "repair" },
            { label = "🧽 Nettoyer Véhicule", value = "clean" },
            { label = "🚗 Mettre en fourrière", value = "impound" }
        }
    }
}