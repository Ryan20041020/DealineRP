const statusDisplay = document.getElementById("status");
const progressBar = document.getElementById("progress");
const percentageDisplay = document.getElementById("percentage");

// Écouteur d'événements officiel de FiveM
window.addEventListener('message', function(e) {
    if (e.data.eventName === 'loadProgress') {
        const loadPercent = e.data.loadFraction * 100;

        // Mise à jour de la barre
        progressBar.style.width = loadPercent + "%";
        percentageDisplay.innerHTML = Math.round(loadPercent) + "%";
    }
});

// Gestion des messages techniques (facultatif, pour faire joli)
const technicalNames = [
    "Initialisation du système...",
    "Chargement des assets Deadline...",
    "Synchronisation RP...",
    "Connexion au serveur..."
];

let idx = 0;
setInterval(() => {
    if (idx < technicalNames.length) {
        // On change le texte de temps en temps si le chargement est long
        // statusDisplay.innerText = technicalNames[idx]; 
        idx++;
    }
}, 3000);