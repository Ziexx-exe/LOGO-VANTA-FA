const wrap = document.getElementById('ctx');
const menu = document.getElementById('ctx-menu');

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

window.addEventListener('message', (e) => {
  const { action, data } = e.data;
  if (action === 'open') render(data.items || []);
  else if (action === 'close') wrap.classList.add('hidden');
});

function render(items) {
  menu.innerHTML = '';
  items.forEach((item, index) => {
    if (item.type === 'header') {
      const h = document.createElement('div');
      h.className = 'ctx-header';
      h.textContent = item.label;
      menu.appendChild(h);
      return;
    }
    const el = document.createElement('div');
    el.className = 'ctx-item';
    el.style.animation = `slideIn 0.2s ${index * 0.03}s cubic-bezier(0.34, 1.4, 0.64, 1) both`;
    el.innerHTML = `${ICONS[item.icon] || ICONS.info}<span>${escapeHtml(item.label)}</span>`;
    el.addEventListener('click', () => {
      post('select', { item });
      wrap.classList.add('hidden');
    });
    el.addEventListener('mouseenter', () => post('hover'));
    menu.appendChild(el);
  });
  wrap.classList.remove('hidden');
}

document.addEventListener('keydown', (e) => {
  if (e.key === 'Escape') {
    post('close');
    wrap.classList.add('hidden');
  }
});

document.addEventListener('contextmenu', (e) => {
  if (!wrap.classList.contains('hidden')) e.preventDefault();
});

function escapeHtml(str) {
  const div = document.createElement('div');
  div.textContent = String(str);
  return div.innerHTML;
}
