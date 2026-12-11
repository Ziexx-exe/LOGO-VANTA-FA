const wrap = document.getElementById('ctx');
const menu = document.getElementById('ctx-menu');

let items = [];
let index = -1;
let soundOn = true;

const ICONS = {
  id: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="4" width="18" height="16" rx="3"/><circle cx="9" cy="11" r="2.4"/><path d="M14 9h4M14 13h4M5.5 17c.8-1.6 2-2.4 3.5-2.4s2.7.8 3.5 2.4"/></svg>',
  info: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><path d="M12 16v-4m0-4h.01"/></svg>',
  cash: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="2" y="6" width="20" height="12" rx="2"/><circle cx="12" cy="12" r="2.6"/><path d="M6 12h.01M18 12h.01"/></svg>',
  cuff: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="8" cy="14" r="4.5"/><circle cx="17" cy="16" r="3.5"/><path d="M11 8V5m0 0h3"/></svg>',
  search: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="7"/><path d="M21 21l-4.3-4.3"/></svg>',
  escort: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="7" cy="7" r="3.5"/><circle cx="17" cy="9" r="3"/><path d="M2 20c0-3 2.2-5 5-5s5 2 5 5M13 20c0-2.5 1.8-4 4-4s4 1.5 4 4"/></svg>',
  carry: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="5" r="2.5"/><path d="M12 8v6m0 0l-4 6m4-6l4 6"/></svg>',
  lock: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="5" y="11" width="14" height="9" rx="2"/><path d="M8 11V7a4 4 0 018 0v4"/></svg>',
  trunk: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M3 16l2-6h14l2 6M5 16v3h14v-3"/><path d="M7 10V6h10v4"/></svg>',
  hood: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M4 12l2-5h12l2 5M4 12h16v4H4z"/><path d="M12 7v-3"/></svg>',
};

function post(name, data = {}) {
  return fetch(`https://${GetParentResourceName()}/${name}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(data),
  }).catch(() => {});
}

/* ---------- Sons générés ---------- */
let audioCtx = null;
function beep(freq, duration = 0.05, gain = 0.03) {
  if (!soundOn) return;
  try {
    if (!audioCtx) audioCtx = new (window.AudioContext || window.webkitAudioContext)();
    const osc = audioCtx.createOscillator();
    const g = audioCtx.createGain();
    osc.type = 'sine';
    osc.frequency.value = freq;
    g.gain.setValueAtTime(gain, audioCtx.currentTime);
    g.gain.exponentialRampToValueAtTime(0.0001, audioCtx.currentTime + duration);
    osc.connect(g); g.connect(audioCtx.destination);
    osc.start(); osc.stop(audioCtx.currentTime + duration);
  } catch (e) { /* audio indisponible */ }
}

function selectableItems() {
  const els = [...menu.querySelectorAll('.ctx-item')];
  return els;
}

function setActive(idx, silent) {
  const els = selectableItems();
  if (els.length === 0) return;
  index = ((idx % els.length) + els.length) % els.length;
  els.forEach((el, i) => el.classList.toggle('active', i === index));
  els[index].scrollIntoView({ block: 'nearest' });
  if (!silent) beep(520, 0.04, 0.025);
}

window.addEventListener('message', (e) => {
  const { action, data } = e.data;
  if (action === 'open') {
    items = data.items || [];
    soundOn = data.sound !== false;
    render(items);
    setActive(firstSelectable(), true);
  } else if (action === 'close') {
    wrap.classList.add('hidden');
    index = -1;
  }
});

function firstSelectable() {
  const first = items.findIndex((it) => it.type !== 'header');
  return first < 0 ? 0 : first;
}

function render(list) {
  menu.innerHTML = '';
  let selectableIdx = 0;
  list.forEach((item, i) => {
    if (item.type === 'header') {
      const h = document.createElement('div');
      h.className = 'ctx-header';
      h.textContent = item.label;
      menu.appendChild(h);
      return;
    }
    const el = document.createElement('div');
    el.className = 'ctx-item' + (item.danger ? ' danger' : '');
    el.dataset.idx = i;
    el.style.animation = `slideIn 0.2s ${i * 0.03}s cubic-bezier(0.34, 1.4, 0.64, 1) both`;
    el.innerHTML = `${ICONS[item.icon] || ICONS.info}<span>${escapeHtml(item.label)}</span>`;
    el.addEventListener('click', () => choose(i));
    el.addEventListener('mouseenter', () => { setActive(selectableIdx); });
    el.addEventListener('mouseleave', () => {});
    el._selectableIdx = selectableIdx;
    selectableIdx++;
    menu.appendChild(el);
  });
  wrap.classList.remove('hidden');
}

function choose(i) {
  const item = items[i];
  if (!item || item.type === 'header') return;
  beep(620, 0.06, 0.045);
  setTimeout(() => beep(880, 0.08, 0.04), 50);
  post('select', { item });
  wrap.classList.add('hidden');
  index = -1;
}

document.addEventListener('keydown', (e) => {
  if (wrap.classList.contains('hidden')) return;
  const els = selectableItems();
  switch (e.key) {
    case 'ArrowUp':
      setActive(index < 0 ? els.length - 1 : index - 1);
      break;
    case 'ArrowDown':
      setActive(index < 0 ? 0 : index + 1);
      break;
    case 'Enter': {
      if (index < 0) return;
      const el = els[index];
      if (el) choose(parseInt(el.dataset.idx, 10));
      break;
    }
    case 'Backspace':
    case 'Escape':
      beep(340, 0.06, 0.03);
      post('close');
      wrap.classList.add('hidden');
      index = -1;
      break;
    default:
      return;
  }
  e.preventDefault();
});

document.addEventListener('contextmenu', (e) => {
  if (!wrap.classList.contains('hidden')) e.preventDefault();
});

function escapeHtml(str) {
  const div = document.createElement('div');
  div.textContent = String(str);
  return div.innerHTML;
}
