window.addEventListener('message', function(event) {
    if (event.data.type === "update") {
        if (event.data.visible) {
            $(".speedo-container").fadeIn(100);
            $(".speed-value").text(event.data.speed);

            // Petit effet visuel : Rouge vif si on dépasse 150 km/h
            if (event.data.speed > 150) {
                $(".speed-value").css("color", "#ff0000").css("text-shadow", "4px 4px 0px #000");
            } else {
                $(".speed-value").css("color", "white").css("text-shadow", "4px 4px 0px #8a0303");
            }
        } else {
            $(".speedo-container").fadeOut(200);
        }
    }
});