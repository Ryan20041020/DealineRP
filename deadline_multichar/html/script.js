window.addEventListener('message', (e) => {
    if (e.data.type === "show") {
        $("body").fadeIn(500);
    }

    // SETUP DES NOMS
    if (e.data.type === "setup") {
        if (e.data.chars) {
            $("#btn-1").text(e.data.chars[1] || "EMPLACEMENT VIDE");
            $("#btn-2").text(e.data.chars[2] || "EMPLACEMENT VIDE");
            $("#btn-3").text(e.data.chars[3] || "EMPLACEMENT VIDE");
        }
        // Reset visuel
        $(".slot-btn").removeClass("selected");
    }

    if (e.data.type === "hide") {
        $("body").fadeOut(500);
    }
});

function select(s) {
    $.post('https://deadline_multichar/selectSlot', JSON.stringify({ slot: s }));

    // Visuel Rouge
    $(".slot-btn").removeClass("selected");
    $("#btn-" + s).addClass("selected");
}

function play() {
    $.post('https://deadline_multichar/play', JSON.stringify({}));
}