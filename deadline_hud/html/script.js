window.addEventListener('message', function(event) {
    const data = event.data;

    if (data.action === "toggle_hud") {
        data.status ? $("body").fadeIn(200) : $("body").fadeOut(200);
    }

    if (data.action === "update_hud") {
        $("#health").css("width", data.health + "%");
        $("#armor").css("width", data.armor + "%");
        $("#hunger").css("width", data.hunger + "%");
        $("#thirst").css("width", data.thirst + "%");

        if (data.inVeh) {
            $("#fuel-container").show();
            $("#fuel").css("width", data.fuel + "%");
        } else {
            $("#fuel-container").hide();
        }
    }

    if (data.action === "notify") {
        const id = Math.random().toString(36).substr(2, 9);
        $("#notifications").append(`<div id="${id}" class="notification" style="border-left: 4px solid ${data.color}">${data.message}</div>`);
        setTimeout(() => { $(`#${id}`).fadeOut(500, function() { $(this).remove(); }); }, 3000);
    }
});