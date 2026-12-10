let characters = [];
let maxSlots = 3;
let sex = 'm';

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
    characters = data.characters || [];
    maxSlots = data.maxSlots || 3;
    render();
    document.getElementById('chars').classList.remove('hidden');
  }
});

function render() {
  const grid = document.getElementById('grid');
  grid.innerHTML = '';
  for (let i = 0; i < maxSlots; i++) {
    const c = characters[i];
    const el = document.createElement('div');
    if (c) {
      el.className = 'char-card';
      el.innerHTML = `<div class="name">${escapeHtml(c.firstname)} ${escapeHtml(c.lastname)}</div>
        <div class="meta">${escapeHtml(c.job || 'Sans emploi')} — ${escapeHtml(String(c.dob || ''))}</div>
        <div class="delete">Supprimer</div>`;
      el.addEventListener('click', (ev) => {
        if (ev.target.classList.contains('delete')) {
          if (confirm(`Supprimer ${c.firstname} ${c.lastname} définitivement ?`)) post('delete', { id: c.id });
          return;
        }
        post('select', { id: c.id });
        document.getElementById('chars').classList.add('hidden');
      });
    } else {
      el.className = 'char-card empty';
      el.textContent = 'Emplacement libre';
      el.addEventListener('click', openCreate);
    }
    grid.appendChild(el);
  }
}

function openCreate() {
  document.getElementById('create-modal').classList.remove('hidden');
}

document.getElementById('btn-create').addEventListener('click', openCreate);
document.getElementById('btn-cancel').addEventListener('click', () => {
  document.getElementById('create-modal').classList.add('hidden');
});
document.querySelectorAll('.sex-btn').forEach((b) => b.addEventListener('click', () => {
  document.querySelectorAll('.sex-btn').forEach((x) => x.classList.remove('active'));
  b.classList.add('active');
  sex = b.dataset.sex;
}));
document.getElementById('btn-save').addEventListener('click', () => {
  post('create', {
    firstname: document.getElementById('f-first').value,
    lastname: document.getElementById('f-last').value,
    dob: document.getElementById('f-dob').value,
    height: document.getElementById('f-height').value,
    sex,
  });
  document.getElementById('create-modal').classList.add('hidden');
});

document.addEventListener('keydown', (e) => {
  if (e.key === 'Escape') {
    document.getElementById('create-modal').classList.add('hidden');
  }
});

function escapeHtml(str) {
  const div = document.createElement('div');
  div.textContent = String(str);
  return div.innerHTML;
}
