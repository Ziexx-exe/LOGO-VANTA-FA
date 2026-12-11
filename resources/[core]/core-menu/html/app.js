/* ============================================================
   AURORA Menu Engine v2 — navigation flèches, sous-menus, sons
   ============================================================ */

const state = {
  open: false,
  title: 'MENU',
  kicker: 'AURORA',
  subtitle: '',
  root: [],          // items racine
  stack: [],         // pile des pages de sous-menus [{ title, kicker, subtitle, items, index }]
  items: [],         // page courante
  index: 0,
  breadcrumb: [],
  sound: true,
};

const $ = (id) => document.getElementById(id);

function post(name, data = {}) {
  return fetch(`https://${GetParentResourceName()}/${name}`, {
    method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(data),
  }).catch(() => {});
}

/* ---------- Sons (générés, aucun fichier) ---------- */
let audioCtx = null;
function beep(freq, duration = 0.05, type = 'sine', gain = 0.04) {
  if (!state.sound) return;
  try {
    if (!audioCtx) audioCtx = new (window.AudioContext || window.webkitAudioContext)();
    const osc = audioCtx.createOscillator();
    const g = audioCtx.createGain();
    osc.type = type;
    osc.frequency.value = freq;
    g.gain.setValueAtTime(gain, audioCtx.currentTime);
    g.gain.exponentialRampToValueAtTime(0.0001, audioCtx.currentTime + duration);
    osc.connect(g); g.connect(audioCtx.destination);
    osc.start(); osc.stop(audioCtx.currentTime + duration);
  } catch (e) { /* audio indisponible */ }
}
const S = {
  move:   () => beep(520, 0.04, 'sine', 0.03),
  change: () => beep(660, 0.05, 'sine', 0.035),
  select: () => { beep(620, 0.06, 'sine', 0.05); setTimeout(() => beep(880, 0.09, 'sine', 0.045), 55); },
  back:   () => beep(340, 0.07, 'sine', 0.035),
  open:   () => { beep(440, 0.07, 'sine', 0.04); setTimeout(() => beep(660, 0.1, 'sine', 0.04), 70); },
};

/* ---------- Rendu ---------- */

function renderItem(item, idx) {
  if (item.type === 'separator') {
    return `<div class="am-sep">${escapeHtml(item.label || '')}</div>`;
  }
  const active = idx === state.index ? ' active' : '';
  const danger = item.danger ? ' danger' : '';
  const disabled = item.disabled ? ' disabled' : '';
  const sub = item.type === 'submenu' ? '<span class="am-chev">›</span>' : '';
  let value = '';
  if (item.type === 'list' && item.values && item.values.length > 0) {
    value = `<div class="am-value"><span class="am-arrow">◀</span> ${escapeHtml(String(item.values[item.index || 0]))} <span class="am-arrow">▶</span></div>`;
  } else if (item.type === 'toggle') {
    value = `<div class="am-toggle ${item.value ? 'on' : ''}"></div>`;
  } else if (item.type === 'slider') {
    const min = item.min || 0, max = item.max || 100;
    const pct = Math.round(((item.value || min) - min) / Math.max(1, max - min) * 100);
    value = `<div class="am-slider"><div class="fill" style="width:${pct}%"></div></div>
      <div class="am-value" style="margin:0">${item.value || min}</div>`;
  }
  const badge = item.badge ? `<span class="am-badge">${escapeHtml(String(item.badge))}</span>` : '';
  return `<div class="am-item${active}${danger}${disabled}" data-idx="${idx}">
    <span class="am-idx">${String(idx + 1).padStart(2, '0')}</span>
    <span class="am-ico">${escapeHtml(item.icon || '✦')}</span>
    <div class="am-body">
      <div class="am-label">${escapeHtml(item.label || '')}${badge}</div>
      ${value}
    </div>
    ${sub}
  </div>`;
}

function render() {
  const page = state.stack.length > 0 ? state.stack[state.stack.length - 1] : state;
  $('am-title').textContent = page.title || state.title;
  $('am-kicker').textContent = page.kicker || state.kicker;
  $('am-subtitle').textContent = page.subtitle || state.subtitle;
  const crumb = state.breadcrumb.join('  ›  ');
  $('am-crumb').textContent = crumb;
  $('am-crumb').style.display = crumb ? 'block' : 'none';

  const container = $('am-items');
  container.innerHTML = page.items.map((it, idx) => renderItem(it, idx)).join('');
  container.querySelectorAll('.am-item').forEach((el) => {
    el.addEventListener('click', () => {
      const idx = parseInt(el.dataset.idx, 10);
      if (state.index !== idx) { state.index = idx; render(); }
      else selectCurrent();
    });
    el.addEventListener('mouseenter', () => {
      const idx = parseInt(el.dataset.idx, 10);
      if (state.index !== idx) { state.index = idx; render(); }
    });
  });
  renderDesc();
  const active = container.querySelector('.am-item.active');
  if (active) active.scrollIntoView({ block: 'nearest' });
}

function currentPage() {
  return state.stack.length > 0 ? state.stack[state.stack.length - 1] : state;
}

function currentItem() {
  const page = currentPage();
  return page.items[state.index] || null;
}

function renderDesc() {
  const item = currentItem();
  if (!item || item.type === 'separator') { $('am-desc').style.visibility = 'hidden'; return; }
  $('am-desc').style.visibility = 'visible';
  $('am-desc-icon').textContent = item.icon || '✦';
  $('am-desc-label').textContent = item.label || '';
  $('am-desc-text').innerHTML = item.descHtml || escapeHtml(item.desc || 'Aucune description.');
}

/* ---------- Navigation ---------- */

function move(dir) {
  const page = currentPage();
  const len = page.items.length;
  if (len === 0) return;
  let idx = state.index;
  for (let i = 0; i < len; i++) {
    idx = (idx + dir + len) % len;
    const it = page.items[idx];
    if (it && it.type !== 'separator' && !it.disabled) break;
  }
  state.index = idx;
  S.move();
  render();
}

function adjust(dir) {
  const item = currentItem();
  if (!item || item.disabled) return;
  if (item.type === 'list' && item.values && item.values.length > 0) {
    const len = item.values.length;
    item.index = ((item.index || 0) + dir + len) % len;
    S.change();
    render();
    post('change', { id: item.id, value: item.values[item.index], index: item.index });
  } else if (item.type === 'slider') {
    const min = item.min || 0, max = item.max || 100, step = item.step || 1;
    item.value = Math.min(max, Math.max(min, (item.value || min) + dir * step));
    S.change();
    render();
    post('change', { id: item.id, value: item.value });
  }
}

function enterSubmenu(item) {
  const page = {
    title: item.label,
    kicker: state.title,
    subtitle: item.subtitle || '',
    items: item.items || [],
  };
  state.stack.push(page);
  state.breadcrumb.push(item.label);
  state.index = 0;
  while (page.items[state.index] && (page.items[state.index].type === 'separator' || page.items[state.index].disabled)) state.index++;
  S.select();
  render();
}

function exitSubmenu(notify) {
  if (state.stack.length === 0) return false;
  state.stack.pop();
  state.breadcrumb.pop();
  state.index = 0;
  S.back();
  render();
  if (notify) post('back', { level: state.stack.length });
  return true;
}

function selectCurrent() {
  const item = currentItem();
  if (!item || item.disabled || item.type === 'separator') return;
  if (item.type === 'toggle') {
    item.value = !item.value;
    S.change();
    render();
    post('change', { id: item.id, value: item.value });
    return;
  }
  if (item.type === 'submenu' && item.items && item.items.length > 0) {
    enterSubmenu(item);
    return;
  }
  S.select();
  post('select', {
    id: item.id,
    value: item.type === 'list' ? (item.values ? item.values[item.index || 0] : null) : (item.value !== undefined ? item.value : null),
    item,
  });
}

function close(send) {
  if (!state.open) return;
  state.open = false;
  const el = $('aurora-menu');
  el.classList.add('closing');
  setTimeout(() => { el.classList.add('hidden'); el.classList.remove('closing'); }, 160);
  state.stack = [];
  state.breadcrumb = [];
  if (send) post('back', { level: 0 });
}

/* ---------- Messages du client Lua ---------- */

window.addEventListener('message', (e) => {
  const { action, data } = e.data;
  if (action === 'open') {
    state.open = true;
    state.title = data.title || 'MENU';
    state.kicker = data.kicker || 'AURORA';
    state.subtitle = data.subtitle || '';
    state.root = data.items || [];
    state.items = state.root;
    state.stack = [];
    state.breadcrumb = [];
    state.sound = data.sound !== false;
    state.index = 0;
    while (state.root[state.index] && (state.root[state.index].type === 'separator' || state.root[state.index].disabled)) state.index++;
    render();
    $('aurora-menu').classList.remove('hidden');
    S.open();
  } else if (action === 'close') {
    close(false);
  } else if (action === 'update') {
    const page = currentPage();
    page.items = data.items || page.items;
    if (state.index >= page.items.length) state.index = 0;
    render();
  }
});

document.addEventListener('keydown', (e) => {
  if (!state.open) return;
  switch (e.key) {
    case 'ArrowUp': move(-1); break;
    case 'ArrowDown': move(1); break;
    case 'ArrowLeft': adjust(-1); break;
    case 'ArrowRight': adjust(1); break;
    case 'Enter': selectCurrent(); break;
    case 'Backspace': if (!exitSubmenu(true)) close(true); break;
    case 'Escape': close(true); break;
    default: return;
  }
  e.preventDefault();
});

function escapeHtml(str) {
  const div = document.createElement('div');
  div.textContent = String(str);
  return div.innerHTML;
}
