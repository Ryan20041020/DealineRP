window.addEventListener('message', function(event) {
    if (event.data.action === "open_death_menu") {
        $("body").fadeIn(500);
        startTimer(600); // 10 minutes
    } else if (event.data.action === "close_death_menu") {
        $("body").fadeOut(500);
    }
});

function startTimer(duration) {
    let timer = duration,
        minutes, seconds;
    let interval = setInterval(function() {
        minutes = parseInt(timer / 60, 10);
        seconds = parseInt(timer % 60, 10);

        minutes = minutes < 10 ? "0" + minutes : minutes;
        seconds = seconds < 10 ? "0" + seconds : seconds;

        $('#death-timer').text(minutes + ":" + seconds);

        if (--timer < 0) {
            clearInterval(interval);
            // On peut forcer une action ici si besoin
        }
    }, 1000);
}

$("#btn-hospital").click(function() {
    $.post(`https://${GetParentResourceName()}/respawn_hospital`, JSON.stringify({}));
});