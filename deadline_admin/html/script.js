window.addEventListener('message', function(event) {
    if (event.data.action === "open") {
        $("body").show();
        renderResources(event.data.resources);
        renderPlayers(event.data.players);
    }
});

function renderResources(res) {
    let html = "";
    res.forEach(r => {
        html += `<div class="card">
            <span>${r.name}</span>
            <div class="actions">
                <button onclick="resAction('${r.name}', 'restart')">🔄</button>
                <button onclick="resAction('${r.name}', 'stop')">🛑</button>
            </div>
        </div>`;
    });
    $("#res-list").html(html);
}

function renderPlayers(plrs) {
    let html = "";
    plrs.forEach(p => {
        html += `<div class="card">
            <span>[${p.id}] ${p.name} (${p.ping}ms)</span>
            <div class="actions">
                <button onclick="plrAction(${p.id}, 'goto')">📍</button>
                <button onclick="plrAction(${p.id}, 'revive')">❤️</button>
                <button class="danger" onclick="plrAction(${p.id}, 'kick')">❌</button>
            </div>
        </div>`;
    });
    $("#plr-list").html(html);
}

function showTab(id) {
    $(".tab").removeClass("active");
    $("#" + id).addClass("active");
}

function resAction(n, t) { $.post(`https://${GetParentResourceName()}/doResource`, JSON.stringify({ name: n, type: t })); }

function plrAction(i, t) { $.post(`https://${GetParentResourceName()}/doPlayer`, JSON.stringify({ id: i, type: t })); }

function closeMenu() { $("body").hide();
    $.post(`https://${GetParentResourceName()}/close`, JSON.stringify({})); }