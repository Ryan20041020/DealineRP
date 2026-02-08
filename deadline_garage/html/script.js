// --- CONFIGURATION COULEURS ---
const colorDatabase = {
    "Noirs & Gris": [0, 147, 1, 11, 21, 12, 13],
    "Blancs": [111, 112, 131, 106, 121, 122],
    "Rouges": [27, 28, 29, 30, 31, 32, 33, 34, 35, 39],
    "Bleus": [61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 73, 83],
    "Verts": [49, 50, 51, 52, 53, 54, 92, 125, 128, 151],
    "Jaunes & Or": [88, 89, 91, 126, 37, 158, 159, 160],
    "Oranges": [36, 38, 41, 123, 124, 130, 138],
    "Violets & Roses": [135, 136, 137, 142, 145, 80, 81, 82],
    "Métaux & Chrome": [117, 118, 119, 120]
};

const colorNames = {
    0: "Noir Profond",
    147: "Noir Carbone",
    1: "Gris Graphite",
    11: "Gris Anthracite",
    12: "Noir Mat",
    13: "Gris Mat",
    21: "Argent Minuit",
    111: "Blanc Éclatant",
    112: "Blanc Givre",
    131: "Blanc Coton",
    106: "Blanc Crème",
    121: "Blanc Mat",
    122: "Gris Mat Clair",
    27: "Rouge Standard",
    28: "Rouge Torino",
    29: "Rouge Formula",
    30: "Rouge Blaze",
    31: "Rouge Gracieux",
    32: "Rouge Grenat",
    33: "Rouge Désert",
    34: "Rouge Cabernet",
    35: "Rouge Candy",
    39: "Rouge Mat",
    61: "Bleu Galaxie",
    62: "Bleu Foncé",
    63: "Bleu Saxon",
    64: "Bleu Sport",
    65: "Bleu Mariner",
    66: "Bleu Port",
    67: "Bleu Diamant",
    68: "Bleu Surf",
    69: "Bleu Nautique",
    70: "Bleu Lumineux",
    73: "Bleu Ultra",
    83: "Bleu Mat",
    49: "Vert Foncé",
    50: "Vert Racing",
    51: "Vert Mer",
    52: "Vert Olive",
    53: "Vert Vif",
    54: "Vert Essence",
    92: "Vert Lime Mat",
    125: "Vert Sec",
    128: "Vert Kaki",
    151: "Vert Forêt Mat",
    88: "Jaune Taxi",
    89: "Jaune Course",
    91: "Jaune Paille",
    126: "Jaune Mat",
    37: "Or Classique",
    158: "Or Pur",
    159: "Or Brossé",
    160: "Or Pâle",
    36: "Orange Tangerine",
    38: "Orange Vif",
    41: "Orange Mat",
    123: "Orange Clair",
    124: "Orange Pêche",
    130: "Orange Solaire",
    138: "Orange Rouille",
    135: "Rose Vif",
    136: "Rose Saumon",
    137: "Rose Vermeil",
    142: "Violet Nuit",
    145: "Violet Vif",
    80: "Violet Schafter",
    81: "Violet Minuit",
    82: "Violet Mat",
    117: "Acier Brossé",
    118: "Acier Noir",
    119: "Aluminium",
    120: "Chrome"
};

const modsMap = {
    0: { name: "Aileron", cat: "C" },
    1: { name: "Pare-choc Avant", cat: "C" },
    2: { name: "Pare-choc Arrière", cat: "C" },
    3: { name: "Jupes Latérales", cat: "C" },
    4: { name: "Échappement", cat: "C" },
    5: { name: "Arceau Cage", cat: "C" },
    6: { name: "Calandre", cat: "C" },
    7: { name: "Capot", cat: "C" },
    8: { name: "Aile Gauche", cat: "C" },
    9: { name: "Aile Droite", cat: "C" },
    10: { name: "Toit", cat: "C" },
    11: { name: "Moteur (Tune)", cat: "P" },
    12: { name: "Freins", cat: "P" },
    13: { name: "Transmission", cat: "P" },
    14: { name: "Klaxon", cat: "C" },
    15: { name: "Suspension", cat: "P" },
    16: { name: "Blindage", cat: "P" },
    18: { name: "Turbo", cat: "P" },
    22: { name: "Phares Xénon", cat: "L" },
    25: { name: "Support Plaque", cat: "C" },
    27: { name: "Design Intérieur", cat: "I" },
    28: { name: "Ornements", cat: "I" },
    29: { name: "Tableau de Bord", cat: "I" },
    30: { name: "Cadrans", cat: "I" },
    31: { name: "Haut-Parleurs", cat: "I" },
    32: { name: "Sièges", cat: "I" },
    33: { name: "Volant", cat: "I" },
    34: { name: "Levier Vitesse", cat: "I" },
    48: { name: "Livery (Autocollants)", cat: "C" }
};

const wheelTypes = [
    { id: 0, name: "Sport" }, { id: 1, name: "Muscle" }, { id: 2, name: "Lowrider" }, { id: 3, name: "SUV" },
    { id: 4, name: "Offroad" }, { id: 5, name: "Tuner" }, { id: 6, name: "Moto" }, { id: 7, name: "High End" }
];

let history = [];
let availableCaps = [];
let currentIndex = 0; // Index du bouton sélectionné au clavier

window.addEventListener('message', function(event) {
    if (event.data.type === "open") {
        $("body").fadeIn(200);
        availableCaps = event.data.caps.mods || [];
        showMainMenu();
    } else if (event.data.type === "close") {
        $("body").fadeOut(200);
    }
});

// --- NAVIGATION CLAVIER ---
document.onkeydown = function(data) {
    const buttons = $(".btn-nav, .btn-item, .preset-black, .preset-white");
    if (buttons.length === 0) return;

    // FLÈCHE BAS
    if (data.which == 40) {
        currentIndex = (currentIndex + 1 >= buttons.length) ? 0 : currentIndex + 1;
        updateSelection(buttons);
    }
    // FLÈCHE HAUT
    else if (data.which == 38) {
        currentIndex = (currentIndex - 1 < 0) ? buttons.length - 1 : currentIndex - 1;
        updateSelection(buttons);
    }
    // ENTRÉE (Valider)
    else if (data.which == 13) {
        $(buttons[currentIndex]).click();
    }
    // ECHAP / BACKSPACE (Retour)
    else if (data.which == 27 || data.which == 8) {
        goBack();
    }
    // FLÈCHE DROITE (Valider sur les menus nav)
    else if (data.which == 39) {
        if ($(buttons[currentIndex]).hasClass('btn-nav')) {
            $(buttons[currentIndex]).click();
        }
    }
    // FLÈCHE GAUCHE (Retour)
    else if (data.which == 37) {
        goBack();
    }
};

function updateSelection(buttons) {
    buttons.removeClass("selected-keyboard");
    const activeBtn = $(buttons[currentIndex]);
    activeBtn.addClass("selected-keyboard");

    // Scroll automatique si le bouton est hors champ
    const container = $(".scroll-area");
    const containerTop = container.scrollTop();
    const containerBottom = containerTop + container.height();
    const elemTop = activeBtn.position().top + containerTop;
    const elemBottom = elemTop + activeBtn.outerHeight();

    if (elemBottom > containerBottom) {
        container.scrollTop(elemBottom - container.height());
    } else if (elemTop < containerTop) {
        container.scrollTop(elemTop);
    }
}

// --- FONCTIONS MENUS ---
function showMainMenu() {
    history = [];
    currentIndex = 0;
    updateHeader("MENU PRINCIPAL");
    updateFooter("FERMER", "closeMenu()");
    let html = `
        <div class="category">STYLES PRÉDÉFINIS</div>
        <button class="btn-item preset-black" onclick="postAction('preset_black')">⚫ FULL BLACK MAT</button>
        <button class="btn-item preset-white" onclick="postAction('preset_white')">⚪ FULL WHITE MAT</button>
        <div class="category">MAINTENANCE</div>
        <button class="btn-item" onclick="postAction('repair')">🔧 Réparer & Laver</button>
        <button class="btn-item" onclick="postAction('perf')">🔥 Full Performance</button>
        <div class="category">CATEGORIES</div>
        <button class="btn-nav" onclick="showPaintMenu()">Peintures ></button>
        <button class="btn-nav" onclick="showBodyMenu()">Carrosserie ></button>
        <button class="btn-nav" onclick="showWheelsMenu()">Roues & Jantes ></button>
        <button class="btn-nav" onclick="showLightingMenu()">Éclairage & Néons ></button>
        <button class="btn-nav" onclick="showInteriorMenu()">Intérieur ></button>
        <button class="btn-nav" onclick="showPerfMenu()">Moteur & Performance ></button>
    `;
    $("#content").html(html);
    setTimeout(() => updateSelection($(".btn-nav, .btn-item, .preset-black, .preset-white")), 50);
}

function showPaintMenu() {
    history.push(showMainMenu);
    currentIndex = 0;
    updateHeader("PEINTURES");
    updateFooter("RETOUR", "goBack()");
    let html = `
        <button class="btn-nav" onclick="showColorType('primary')">Peinture Primaire ></button>
        <button class="btn-nav" onclick="showColorType('secondary')">Peinture Secondaire ></button>
        <button class="btn-nav" onclick="showColorType('pearl')">Nacrage ></button>
        <div class="category">HABITACLE</div>
        <button class="btn-nav" onclick="showColorType('dashboard')">Couleur Tableau de Bord ></button>
        <button class="btn-nav" onclick="showColorType('interior')">Couleur Intérieur ></button>
    `;
    $("#content").html(html);
    setTimeout(() => updateSelection($(".btn-nav, .btn-item")), 50);
}

function showBodyMenu() {
    history.push(showMainMenu);
    currentIndex = 0;
    updateHeader("CARROSSERIE");
    updateFooter("RETOUR", "goBack()");
    let html = '';
    html += `<button class="btn-nav" onclick="showSpecialPart('plate', 'Plaque')">Plaque Immatriculation ></button>`;
    html += `<button class="btn-nav" onclick="showSpecialPart('tint', 'Teinte Vitres')">Teinte Vitres ></button>`;
    for (const [id, info] of Object.entries(modsMap)) {
        if (info.cat === 'C' && availableCaps.includes(parseInt(id))) {
            html += `<button class="btn-nav" onclick="showSpecificPart(${id}, '${info.name}')">${info.name} ></button>`;
        }
    }
    $("#content").html(html);
    setTimeout(() => updateSelection($(".btn-nav, .btn-item")), 50);
}

function showPerfMenu() {
    history.push(showMainMenu);
    currentIndex = 0;
    updateHeader("PERFORMANCE");
    updateFooter("RETOUR", "goBack()");
    let html = '';
    for (const [id, info] of Object.entries(modsMap)) {
        if (info.cat === 'P' && availableCaps.includes(parseInt(id))) {
            html += `<button class="btn-nav" onclick="showSpecificPart(${id}, '${info.name}')">${info.name} ></button>`;
        }
    }
    $("#content").html(html);
    setTimeout(() => updateSelection($(".btn-nav, .btn-item")), 50);
}

function showInteriorMenu() {
    history.push(showMainMenu);
    currentIndex = 0;
    updateHeader("INTÉRIEUR");
    updateFooter("RETOUR", "goBack()");
    let hasItems = false;
    let html = '';
    for (const [id, info] of Object.entries(modsMap)) {
        if (info.cat === 'I' && availableCaps.includes(parseInt(id))) {
            html += `<button class="btn-nav" onclick="showSpecificPart(${id}, '${info.name}')">${info.name} ></button>`;
            hasItems = true;
        }
    }
    if (!hasItems) html = '<div class="category" style="text-align:center">Aucune modification intérieur disponible</div>';
    $("#content").html(html);
    setTimeout(() => updateSelection($(".btn-nav, .btn-item")), 50);
}

function showWheelsMenu() {
    history.push(showMainMenu);
    currentIndex = 0;
    updateHeader("ROUES");
    updateFooter("RETOUR", "goBack()");
    let html = `
        <div class="category">JANTES</div>
        <button class="btn-nav" onclick="showWheelTypes()">Catégorie de Jante (Type) ></button>
        <button class="btn-nav" onclick="showSpecificPart(23, 'Choix de la Jante')">Choix de la Jante ></button>
        <button class="btn-nav" onclick="showColorType('wheels')">Couleur des Jantes ></button>
        <div class="category">PNEUS</div>
        <button class="btn-nav" onclick="showTireSmoke()">Couleur Fumée Pneus ></button>
    `;
    $("#content").html(html);
    setTimeout(() => updateSelection($(".btn-nav, .btn-item")), 50);
}

function showWheelTypes() {
    history.push(showWheelsMenu);
    currentIndex = 0;
    updateHeader("TYPE DE JANTE");
    updateFooter("RETOUR", "goBack()");
    let html = '';
    wheelTypes.forEach(t => {
        html += `<button class="btn-item" onclick="setWheelType(${t.id})">${t.name}</button>`;
    });
    $("#content").html(html);
    setTimeout(() => updateSelection($(".btn-item")), 50);
}

function showColorType(type) {
    history.push(function() {
        if (type == 'wheels') showWheelsMenu();
        else if (type == 'dashboard' || type == 'interior') showPaintMenu();
        else showPaintMenu();
    });
    currentIndex = 0;
    updateHeader("CHOIX COULEUR");
    updateFooter("RETOUR", "goBack()");
    let html = '';
    for (let categoryName in colorDatabase) {
        html += `<button class="btn-nav" onclick="showColorList('${type}', '${categoryName}')">${categoryName} ></button>`;
    }
    $("#content").html(html);
    setTimeout(() => updateSelection($(".btn-nav")), 50);
}

function showColorList(type, categoryName) {
    history.push(function() { showColorType(type); });
    currentIndex = 0;
    updateHeader(categoryName.toUpperCase());
    updateFooter("RETOUR", "goBack()");
    let ids = colorDatabase[categoryName];
    let html = '';
    ids.forEach((id) => {
        let nom = colorNames[id] ? colorNames[id] : "Couleur #" + id;
        html += `<button class="btn-item" onclick="applyColor('${type}', ${id})">${nom}</button>`;
    });
    $("#content").html(html);
    setTimeout(() => updateSelection($(".btn-item")), 50);
}

function showSpecificPart(modId, modName) {
    $.post('https://deadline_garage/action', JSON.stringify({ action: 'get_mods', id: modId }), function(data) {
        let backFunc = showBodyMenu;
        if (modId == 23) backFunc = showWheelsMenu;
        else if (modsMap[modId] && modsMap[modId].cat == 'P') backFunc = showPerfMenu;
        else if (modsMap[modId] && modsMap[modId].cat == 'I') backFunc = showInteriorMenu;
        history.push(backFunc);
        currentIndex = 0;
        updateHeader(modName.toUpperCase());
        updateFooter("RETOUR", "goBack()");
        let html = `<button class="btn-item" onclick="applyMod(${modId}, -1)">Origine (Stock)</button>`;
        if (data.mods && data.mods.length > 0) {
            data.mods.forEach((name, index) => {
                html += `<button class="btn-item" onclick="applyMod(${modId}, ${index})">${name}</button>`;
            });
        } else {
            html = '<div class="category" style="text-align:center; margin-top:50px">AUCUNE PIÈCE DISPONIBLE</div>';
        }
        $("#content").html(html);
        setTimeout(() => updateSelection($(".btn-item")), 50);
    });
}

function showLightingMenu() {
    history.push(showMainMenu);
    currentIndex = 0;
    updateHeader("ÉCLAIRAGE");
    updateFooter("RETOUR", "goBack()");
    let html = `
        <div class="category">PHARES</div>
        <button class="btn-item" onclick="applyLighting('xenon_toggle', 0)">💡 Activer Phares Xénon</button>
        <button class="btn-nav" onclick="showXenonColors()">Couleurs Xénon ></button>
        <div class="category">NÉONS</div>
        <button class="btn-item" onclick="applyLighting('neon_toggle', 0)">✨ Installer les 4 Néons</button>
        <button class="btn-nav" onclick="showNeonColors()">Couleurs Néons ></button>
    `;
    $("#content").html(html);
    setTimeout(() => updateSelection($(".btn-nav, .btn-item")), 50);
}

function showXenonColors() {
    history.push(showLightingMenu);
    currentIndex = 0;
    updateHeader("COULEURS XÉNON");
    updateFooter("RETOUR", "goBack()");
    let html = '';
    const xenonColors = [
        { id: 255, name: "Blanc (Stock)" }, { id: 0, name: "Blanc Pur" }, { id: 1, name: "Bleu" }, { id: 2, name: "Bleu Électrique" },
        { id: 3, name: "Vert Menthe" }, { id: 4, name: "Vert Lime" }, { id: 5, name: "Jaune" }, { id: 6, name: "Jaune Or" },
        { id: 7, name: "Orange" }, { id: 8, name: "Rouge" }, { id: 9, name: "Rose Poney" }, { id: 10, name: "Rose Vif" },
        { id: 11, name: "Violet" }, { id: 12, name: "Lumière Noire" }
    ];
    xenonColors.forEach(c => {
        html += `<button class="btn-item" onclick="applyLighting('xenon_color', ${c.id})">${c.name}</button>`;
    });
    $("#content").html(html);
    setTimeout(() => updateSelection($(".btn-item")), 50);
}

function showNeonColors() {
    history.push(showLightingMenu);
    currentIndex = 0;
    updateHeader("COULEURS NÉONS");
    updateFooter("RETOUR", "goBack()");
    let html = '';
    const neonColorsList = [
        { id: 0, name: "Blanc" }, { id: 1, name: "Rouge" }, { id: 2, name: "Bleu" }, { id: 3, name: "Jaune" },
        { id: 4, name: "Rose" }, { id: 5, name: "Vert" }, { id: 6, name: "Orange" }, { id: 7, name: "Cyan" },
        { id: 8, name: "Violet" }, { id: 9, name: "Rose Bonbon" }, { id: 10, name: "Vert Menthe" }, { id: 11, name: "Or" }
    ];
    neonColorsList.forEach(c => {
        html += `<button class="btn-item" onclick="applyLighting('neon_color', ${c.id})">${c.name}</button>`;
    });
    $("#content").html(html);
    setTimeout(() => updateSelection($(".btn-item")), 50);
}

function showTireSmoke() {
    history.push(showWheelsMenu);
    currentIndex = 0;
    updateHeader("FUMÉE PNEUS");
    updateFooter("RETOUR", "goBack()");
    let colors = [
        { id: 0, name: "Blanc" }, { id: 1, name: "Rouge" }, { id: 2, name: "Bleu" }, { id: 3, name: "Jaune" },
        { id: 4, name: "Rose" }, { id: 5, name: "Vert" }, { id: 6, name: "Orange" }, { id: 7, name: "Cyan" },
        { id: 8, name: "Violet" }, { id: 11, name: "Or" }
    ];
    let html = '';
    colors.forEach(c => {
        html += `<button class="btn-item" onclick="applySpecial('smoke', ${c.id})">${c.name}</button>`;
    });
    $("#content").html(html);
    setTimeout(() => updateSelection($(".btn-item")), 50);
}

function showSpecialPart(type, name) {
    history.push(showBodyMenu);
    currentIndex = 0;
    updateHeader(name.toUpperCase());
    updateFooter("RETOUR", "goBack()");
    let html = '';
    if (type === 'tint') {
        ["Aucune", "Noir Pur", "Fumé Foncé", "Fumé Clair", "Stock", "Limo", "Vert"].forEach((t, i) => {
            html += `<button class="btn-item" onclick="applySpecial('tint', ${i})">${t}</button>`;
        });
    } else if (type === 'plate') {
        ["Bleu/Blanc 1", "Jaune/Noir", "Jaune/Bleu", "Bleu/Blanc 2", "Bleu/Blanc 3", "Yankton"].forEach((p, i) => {
            html += `<button class="btn-item" onclick="applySpecial('plate', ${i})">${p}</button>`;
        });
    }
    $("#content").html(html);
    setTimeout(() => updateSelection($(".btn-item")), 50);
}

// --- ACTIONS AJAX ---
function setWheelType(val) { $.post('https://deadline_garage/action', JSON.stringify({ action: 'set_wheel_type', val: val }), function() { showSpecificPart(23, 'Choix de la Jante'); }); }

function applyColor(type, id) { $.post('https://deadline_garage/action', JSON.stringify({ action: 'set_color', type: type, id: id })); }

function applyMod(modId, val) { $.post('https://deadline_garage/action', JSON.stringify({ action: 'set_mod', id: modId, val: val })); }

function applyLighting(type, val) { $.post('https://deadline_garage/action', JSON.stringify({ action: 'set_lighting', type: type, val: val })); }

function applySpecial(type, val) { $.post('https://deadline_garage/action', JSON.stringify({ action: 'set_special', type: type, val: val })); }

function postAction(act) { $.post('https://deadline_garage/action', JSON.stringify({ action: act })); }

function goBack() { if (history.length > 0) { history.pop()(); } else { closeMenu(); } }

function closeMenu() { $.post('https://deadline_garage/close', JSON.stringify({})); }

function updateHeader(text) { $("#menu-subtitle").text(text); }

function updateFooter(text, action) { $("#btn-back").text(text).attr("onclick", action); }

// Remplacement du listener Alt car géré maintenant dans le onkeydown global
document.addEventListener('keydown', function(event) {
    if (event.key === "Alt" || event.keyCode === 18) {
        $.post('https://deadline_garage/action', JSON.stringify({ action: 'enable_cam' }));
    }
});