window.addEventListener('message', function(event) {
    var container = document.getElementById('seatbelt-container');
    var icon = document.querySelector('.belt-icon');

    if (event.data.type === "toggle") {
        container.style.display = event.data.visible ? "block" : "none";
    }

    if (event.data.type === "update") {
        container.style.display = "block";

        if (event.data.status === true) {
            // Attaché
            icon.classList.remove('unbuckled');
            icon.classList.add('buckled');
        } else {
            // Détaché
            icon.classList.remove('buckled');
            icon.classList.add('unbuckled');
        }
    }
});