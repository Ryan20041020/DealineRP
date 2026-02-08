window.addEventListener('message', function(event) {
    if (event.data.action === "open") {
        $("body").fadeIn(200);
        $("#job-label").text(event.data.label);
        let html = "";
        event.data.actions.forEach(act => {
            html += `<button class="btn-action" onclick="exec('${act.value}')">${act.label}</button>`;
        });
        $("#action-list").html(html);
    } else {
        $("body").fadeOut(200);
    }
});

function exec(val) {
    $.post(`https://${GetParentResourceName()}/executeAction`, JSON.stringify({ value: val }));
}

function closeMenu() {
    $.post(`https://${GetParentResourceName()}/close`, JSON.stringify({}));
}