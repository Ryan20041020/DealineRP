window.addEventListener('message', function(event) {
    if (event.data.action === "open") $("body").fadeIn(200);
    else $("body").fadeOut(200);
});

function setWeather(w) { $.post(`https://${GetParentResourceName()}/action`, JSON.stringify({ action: 'weather', value: w })); }

function setTime(h) { $.post(`https://${GetParentResourceName()}/action`, JSON.stringify({ action: 'time', h: h })); }

function closeMenu() { $.post(`https://${GetParentResourceName()}/close`, JSON.stringify({})); }