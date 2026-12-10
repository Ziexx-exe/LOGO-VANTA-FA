/* ============================================================
   AURORA Menu Engine — navigation clavier (flèches) + rendu
   ============================================================ */

const state = {
  open: false,
  title: 'MENU',
  kicker: 'AURORA',
  subtitle: '',
  items: [],
  index: 0,
};

const $ = (id) => document.getElementById(id);

function post(name, data = {}) {
  return fetch(`https://${GetParentResourceName()}/${name}`, {
    method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(data),
  }).catch(() => {});
}

/* ---------- Rendu ---------- */

function iconsFor(item) {
  return item.icon || '✦';
}

function renderItem(item, idx) {
  if (item.type === 'separator') {
    return `<div class="am-sep">${escapeHtml(item.label || '')}</div>`;
  }
  const active = idx === state.index ? ' active' : '';
  const danger = item.danger ? ' danger' : '';
  const disabled = item.disabled ? ' disabled' : '';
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
  } else if (item.desc) {
    value = '';
  }
  return `<div class="am-item${active}${danger}${disabled}" data-idx="${idx}">
    <span class="am-idx">${String(idx + 1).padStart(2, '0')}</span>
    <span class="am-ico">${escapeHtml(iconsFor(item))}</span>
    <div class="am-body">
      <div class="am-label">${escapeHtml(item.label || '')}</div>
      ${value}
    </div>
  </div>`;
}

function render() {
  $('am-title').textContent = state.title || 'MENU';
  $('am-kicker').textContent = state.kicker || 'AURORA';
  $('am-subtitle').textContent = state.subtitle || '';
  const container = $('am-items');
  container.innerHTML = state.items.map((it, idx) => renderItem(it, idx)).join('');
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

function currentItem() {
  return state.items[state.index] || null;
}

function renderDesc() {
  const item = currentItem();
  if (!item) { $('am-desc').style.visibility = 'hidden'; return; }
  $('am-desc').style.visibility = 'visible';
  $('am-desc-icon').textContent = item.icon || '✦';
  $('am-desc-label').textContent = item.label || '';
  $('am-desc-text').innerHTML = item.descHtml || escapeHtml(item.desc || 'Aucune description.');
}

/* ---------- Actions clavier ---------- */

function move(dir) {
  const len = state.items.length;
  if (len === 0) return;
  let idx = state.index;
  for (let i = 0; i < len; i++) {
    idx = (idx + dir + len) % len;
    const it = state.items[idx];
    if (it && it.type !== 'separator' && !it.disabled) break;
  }
  state.index = idx;
  render();
}

function adjust(dir) {
  const item = currentItem();
  if (!item || item.disabled) return;
  if (item.type === 'list' && item.values && item.values.length > 0) {
    const len = item.values.length;
    item.index = ((item.index || 0) + dir + len) % len;
    render();
    post('change', { id: item.id, value: item.values[item.index], index: item.index });
  } else if (item.type === 'slider') {
    const min = item.min || 0, max = item.max || 100, step = item.step || 1;
    item.value = Math.min(max, Math.max(min, (item.value || min) + dir * step));
    render();
    post('change', { id: item.id, value: item.value });
  }
}

function selectCurrent() {
  const item = currentItem();
  if (!item || item.disabled || item.type === 'separator') return;
  if (item.type === 'toggle') {
    item.value = !item.value;
    render();
    post('change', { id: item.id, value: item.value });
    return;
  }
  post('select', { id: item.id, value: item.type === 'list' ? (item.values ? item.values[item.index || 0] : null) : (item.value !== undefined ? item.value : null), item });
}

function close(send) {
  if (!state.open) return;
  state.open = false;
  const el = $('aurora-menu');
  el.classList.add('closing');
  setTimeout(() => { el.classList.add('hidden'); el.classList.remove('closing'); }, 160);
  if (send) post('back', {});
}

/* ---------- Messages du client Lua ---------- */

window.addEventListener('message', (e) => {
  const { action, data } = e.data;
  if (action === 'open') {
    state.open = true;
    state.title = data.title || 'MENU';
    state.kicker = data.kicker || 'AURORA';
    state.subtitle = data.subtitle || '';
    state.items = data.items || [];
    state.index = 0;
    while (state.items[state.index] && (state.items[state.index].type === 'separator' || state.items[state.index].disabled)) state.index++;
    render();
    $('aurora-menu').classList.remove('hidden');
  } else if (action === 'close') {
    close(false);
  } else if (action === 'update') {
    state.items = data.items || state.items;
    if (state.index >= state.items.length) state.index = 0;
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
    case 'Backspace': close(true); break;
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
