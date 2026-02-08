window.addEventListener('message', function(event) {
    if (event.data.action === "open") $("body").fadeIn(200);
    else if (event.data.action === "close") $("body").fadeOut(200);
});

function action(name) {
    $.post(`https://${GetParentResourceName()}/devAction`, JSON.stringify({ action: name }));
}

function spawnVeh() {
    let model = $("#veh-model").val();
    $.post(`https://${GetParentResourceName()}/devAction`, JSON.stringify({ action: 'spawn_veh', value: model }));
}

function closeMenu() {
    $.post(`https://${GetParentResourceName()}/close`, JSON.stringify({}));
}

document.onkeyup = function(data) {
    if (data.which == 27) closeMenu();
};