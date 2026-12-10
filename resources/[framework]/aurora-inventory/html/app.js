let currentItems = [];
let otherItems = null;

function post(name, data = {}) {
  return fetch(`https://${GetParentResourceName()}/${name}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(data),
  }).catch(() => {});
}

window.addEventListener('message', (e) => {
  const { action, data } = e.data;
  if (action === 'show') {
    currentItems = data.items || [];
    otherItems = data.other || null;
    document.getElementById('inv-title').textContent = data.title || 'Inventaire';
    if (otherItems) {
      document.getElementById('other-panel').classList.remove('hidden');
      document.getElementById('other-title').textContent = data.title.startsWith('Coffre') ? 'Coffre' : 'Conteneur';
    } else {
      document.getElementById('other-panel').classList.add('hidden');
    }
    render();
    document.getElementById('inv').classList.remove('hidden');
  } else if (action === 'update') {
    currentItems = data.items || [];
    render();
  } else if (action === 'close') {
    hide();
  }
});

function render() {
  const pg = document.getElementById('player-grid');
  pg.innerHTML = '';
  if (currentItems.length === 0) pg.innerHTML = '<div class="empty-note">Inventaire vide</div>';
  currentItems.forEach((item) => {
    const el = document.createElement('div');
    el.className = 'inv-item';
    el.innerHTML = `<span class="amount">${item.amount}</span><span class="label">${escapeHtml(item.label)}</span>
      <span class="use ${item.usable ? 'usable' : ''}">${item.usable ? 'Utilisable' : ''}</span>`;
    el.addEventListener('dblclick', () => post('move', { item: item.item, amount: 1, direction: 'in' }));
    el.addEventListener('contextmenu', (ev) => { ev.preventDefault(); if (item.usable) post('use', { item: item.item }); });
    pg.appendChild(el);
  });
  const og = document.getElementById('other-grid');
  og.innerHTML = '';
  if (otherItems) {
    if (otherItems.length === 0) og.innerHTML = '<div class="empty-note">Vide</div>';
    otherItems.forEach((item) => {
      const el = document.createElement('div');
      el.className = 'inv-item';
      el.innerHTML = `<span class="amount">${item.amount}</span><span class="label">${escapeHtml(item.label)}</span>`;
      el.addEventListener('dblclick', () => post('move', { item: item.item, amount: 1, direction: 'out' }));
      og.appendChild(el);
    });
  }
}

function hide() {
  document.getElementById('inv').classList.add('hidden');
}

document.addEventListener('keydown', (e) => {
  if (e.key === 'Escape' && !document.getElementById('inv').classList.contains('hidden')) {
    hide();
    post('close');
  }
});

function escapeHtml(str) {
  const div = document.createElement('div');
  div.textContent = String(str);
  return div.innerHTML;
}
