let state = {
    sex: 'M',
    dad: 0,
    mom: 21,
    mix: 50,
    skin: 50,
    eyes: 0,
    hair: 0,
    hair_c1: 0,
    hair_c2: 0,
    beard: -1,
    beard_op: 100,
    beard_c1: 0,
    eyebrow: -1,
    eyebrow_op: 100,
    eyebrow_c1: 0,
    rotation: 180,
    feat_nose: { x: 0, y: 0 },
    feat_nose_profile: { x: 0, y: 0 },
    feat_jaw: { x: 0, y: 0 },
    feat_chin: { x: 0, y: 0 },
    feat_cheeks: { x: 0, y: 0 }
};

const padMapping = {
    'nose': { x: 0, y: 1 },
    'nose-profile': { x: 4, y: 2 },
    'jaw': { x: 13, y: 14 },
    'chin': { x: 15, y: 16 },
    'cheeks': { x: 19, y: 8 }
};

const overlaysList = [
    { id: 0, name: "IMPERFECTIONS", max: 23 }, { id: 3, name: "RIDES", max: 14 },
    { id: 6, name: "ROUGEURS", max: 11 }, { id: 9, name: "TACHES PEAU", max: 17 }
];

const clothesList = [
    { key: 'hat', name: 'CHAPEAU', max: 5 },
    { key: 'jacket', name: 'VESTE', max: 8 },
    { key: 'tshirt', name: 'T-SHIRT', max: 8 },
    { key: 'arms', name: 'BRAS', max: 8 },
    { key: 'pants', name: 'PANTALON', max: 8 },
    { key: 'shoes', name: 'CHAUSSURES', max: 8 }
];

const hairLists = {
    M: [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 72, 73],
    F: [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60]
};

window.addEventListener('message', function(event) {
    if (event.data.type === "open") {
        $("body").fadeIn(300);
        initContent();
        switchTab('identity');
        setCamera('default');
    }
    if (event.data.type === "close") { $("body").fadeOut(300); }
});

function initContent() {
    let ovHTML = "";
    overlaysList.forEach(o => {
        state['ov_' + o.id] = -1;
        state['ov_' + o.id + '_op'] = 100;
        ovHTML += `<div class="control-row"><label class="gothic-label">${o.name}</label><div class="arrows"><button onclick="updateVal('ov_${o.id}', -1, -1, ${o.max})"><i class="fas fa-chevron-left"></i></button><span id="disp-ov_${o.id}">Non</span><button onclick="updateVal('ov_${o.id}', 1, -1, ${o.max})"><i class="fas fa-chevron-right"></i></button></div></div>
        <div class="control-row"><label class="gothic-label">INTENSITÉ</label><div class="slider-container"><input type="range" min="0" max="100" value="100" oninput="updateVal('ov_${o.id}_op', 0, 0, 100, this.value)"></div></div>`;
    });
    $("#overlays-list").html(ovHTML);

    let clHTML = "";
    clothesList.forEach(c => {
        state[c.key] = 1;
        clHTML += `<div class="control-row"><label class="gothic-label">${c.name}</label><div class="arrows"><button onclick="updateVal('${c.key}', -1, 1, ${c.max})"><i class="fas fa-chevron-left"></i></button><span id="disp-${c.key}">1</span><button onclick="updateVal('${c.key}', 1, 1, ${c.max})"><i class="fas fa-chevron-right"></i></button></div></div>`;
    });
    $("#clothes-list").html(clHTML);
    updateHairMax();
}

function updateColor(key, value) {
    state[key] = parseInt(value);
    sendDataToLua(key, value);
}

function updateVal(key, step, min, max, overrideVal, elem) {
    if (key === 'hair') max = hairLists[state.sex].length - 1;
    let val = (overrideVal !== undefined) ? parseInt(overrideVal) : state[key] + step;
    if (val < min) val = min;
    if (val > max) val = max;
    state[key] = val;

    if ($("#disp-" + key).length) {
        let txt = val;
        if (val === -1) txt = "Non";
        $("#disp-" + key).text(txt);
    }
    sendDataToLua(key, val);
}

function sendDataToLua(key, val) {
    if (key === 'dad' || key === 'mom' || key === 'mix' || key === 'skin') {
        $.post('https://deadline_creator/updateSkin', JSON.stringify({ type: 'parents', dad: state.dad, mom: state.mom, mix: state.mix, skin: state.skin }));
    } else if (key === 'eyes') {
        $.post('https://deadline_creator/updateSkin', JSON.stringify({ type: 'eyes', value: val }));
    } else if (key === 'hair') {
        let realId = hairLists[state.sex][val];
        $.post('https://deadline_creator/updateSkin', JSON.stringify({ type: 'hair', value: realId }));
    } else if (key === 'hair_c1' || key === 'hair_c2') {
        $.post('https://deadline_creator/updateSkin', JSON.stringify({ type: 'hair_color', c1: state.hair_c1, c2: state.hair_c2 }));
    } else if (key.startsWith('ov_')) {
        let parts = key.split('_'),
            idx = parts[1];
        if (key.includes('op')) {
            $.post('https://deadline_creator/updateOverlayOpacity', JSON.stringify({ index: idx, value: val / 100.0 }));
        } else { $.post('https://deadline_creator/updateOverlay', JSON.stringify({ index: idx, value: val })); }
    } else if (key === 'beard') {
        $.post('https://deadline_creator/updateOverlay', JSON.stringify({ index: 1, value: val }));
    } else if (key === 'beard_op') {
        $.post('https://deadline_creator/updateOverlayOpacity', JSON.stringify({ index: 1, value: val / 100.0 }));
    } else if (key === 'beard_c1') {
        $.post('https://deadline_creator/updateSkin', JSON.stringify({ type: 'beard_color', value: val }));
    } else if (key === 'eyebrow') {
        $.post('https://deadline_creator/updateOverlay', JSON.stringify({ index: 2, value: val }));
    } else if (key === 'eyebrow_op') {
        $.post('https://deadline_creator/updateOverlayOpacity', JSON.stringify({ index: 2, value: val / 100.0 }));
    } else if (key === 'eyebrow_c1') {
        $.post('https://deadline_creator/updateSkin', JSON.stringify({ type: 'eyebrow_color', value: val }));
    } else if (clothesList.find(c => c.key === key)) {
        $.post('https://deadline_creator/updateSkin', JSON.stringify({ type: 'clothes', comp: key, value: val }));
    }
}

let activePad = null;

function startPad(e, name) {
    activePad = name;
    movePad(e, name);
}
window.addEventListener('mouseup', () => { activePad = null; });

function movePad(e, name) {
    if (activePad !== name) return;
    let rect = document.getElementById('pad-' + name).getBoundingClientRect();
    let x = e.clientX - rect.left;
    let y = e.clientY - rect.top;
    x = Math.max(0, Math.min(rect.width, x));
    y = Math.max(0, Math.min(rect.height, y));
    document.querySelector(`#pad-${name} .pad-point`).style.left = x + 'px';
    document.querySelector(`#pad-${name} .pad-point`).style.top = y + 'px';
    let gtaX = ((x / rect.width) * 2) - 1;
    let gtaY = 1.0 - ((y / rect.height) * 2.0);
    if (name === 'chin') {
        gtaX = -gtaX;
        gtaY = -gtaY;
    }
    let map = padMapping[name];
    if (map) {
        $.post('https://deadline_creator/updateFeature', JSON.stringify({ index: map.x, value: gtaX }));
        $.post('https://deadline_creator/updateFeature', JSON.stringify({ index: map.y, value: gtaY }));
    }
}

function updateRotation(val) { $.post('https://deadline_creator/updateRotation', JSON.stringify({ value: val })); }

function updateHairMax() {
    state.hair = 0;
    $("#disp-hair").text("0");
    updateVal('hair', 0, 0, 999);
}

function changeSex(s) {
    state.sex = s;
    $(".sex-switch button").removeClass("active");
    $("#sex-" + s.toLowerCase()).addClass("active");
    updateHairMax();
    $.post('https://deadline_creator/updateSkin', JSON.stringify({ type: 'sex', value: s }));
}

function switchTab(t) {
    $(".tab-content").removeClass("active");
    $(".nav-tabs button").removeClass("active");
    $("#" + t).addClass("active");
    let idx = ['identity', 'visage', 'style', 'clothes', 'finish'].indexOf(t);
    $(".nav-tabs button").eq(idx).addClass("active");
    if (t == 'visage') setCamera('face');
    else if (t == 'style') setCamera('head');
    else if (t == 'clothes') setCamera('torso');
    else setCamera('default');
}

function setCamera(z) { $.post('https://deadline_creator/updateCamera', JSON.stringify({ zone: z })); }

// FIX : Envoi complet des données au serveur
function saveChar() {
    let f = $("#firstname").val(),
        l = $("#lastname").val();
    if (!f || !l) { $(".save-btn").css("background", "orange").text("NOM MANQUANT !"); return; }
    $("body").fadeOut(500);
    // On envoie TOUT le contenu de 'state' pour que le client Lua puisse récupérer le skin
    $.post('https://deadline_creator/save', JSON.stringify({
        firstName: f,
        lastName: l,
        sex: state.sex
    }));
}