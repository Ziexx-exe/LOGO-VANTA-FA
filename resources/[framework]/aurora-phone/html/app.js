let phoneData = { number: '—', contacts: [], messages: [] };

function post(name, data = {}) {
  return fetch(`https://${GetParentResourceName()}/${name}`, {
    method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(data),
  }).catch(() => {});
}

window.addEventListener('message', (e) => {
  const { action, data } = e.data;
  if (action === 'open') document.getElementById('phone').classList.remove('hidden');
  else if (action === 'data') { phoneData = data; render(); }
});

function render() {
  document.getElementById('p-number').textContent = phoneData.number || '—';
  const msgs = document.getElementById('p-messages');
  msgs.innerHTML = phoneData.messages.length === 0 ? '<div class="p-row"><small>Aucun message</small></div>' : '';
  phoneData.messages.slice().reverse().forEach((m) => {
    const el = document.createElement('div');
    el.className = `p-row ${m.direction}`;
    el.innerHTML = `<b>${escapeHtml(m.direction === 'out' ? '→ ' + m.to_number : '← ' + m.from_number)}</b>
      ${escapeHtml(m.message)}<small>${escapeHtml(String(m.created_at || ''))}</small>`;
    msgs.appendChild(el);
  });
  const cs = document.getElementById('p-contacts');
  cs.innerHTML = phoneData.contacts.length === 0 ? '<div class="p-row"><small>Aucun contact</small></div>' : '';
  phoneData.contacts.forEach((c) => {
    const el = document.createElement('div');
    el.className = 'p-row';
    el.innerHTML = `<span class="del">Supprimer</span><b>${escapeHtml(c.name)}</b><small>${escapeHtml(c.number)}</small>`;
    el.querySelector('.del').addEventListener('click', () => post('removeContact', { id: c.id }));
    cs.appendChild(el);
  });
}

document.getElementById('p-close').addEventListener('click', closePhone);
document.getElementById('p-send').addEventListener('click', () => {
  const to = document.getElementById('p-to').value;
  const text = document.getElementById('p-text').value;
  if (to && text) { post('sendMessage', { to, message: text }); document.getElementById('p-text').value = ''; }
});
document.getElementById('p-addcontact').addEventListener('click', () => {
  const name = document.getElementById('p-cname').value;
  const number = document.getElementById('p-cnumber').value;
  if (name && number) {
    post('addContact', { name, number });
    document.getElementById('p-cname').value = '';
    document.getElementById('p-cnumber').value = '';
  }
});
document.querySelectorAll('.p-tab').forEach((t) => t.addEventListener('click', () => {
  document.querySelectorAll('.p-tab').forEach((x) => x.classList.remove('active'));
  t.classList.add('active');
  document.getElementById('tab-msgs').classList.toggle('hidden', t.dataset.tab !== 'msgs');
  document.getElementById('tab-contacts').classList.toggle('hidden', t.dataset.tab !== 'contacts');
}));

function closePhone() {
  document.getElementById('phone').classList.add('hidden');
  post('close');
}
document.addEventListener('keydown', (e) => { if (e.key === 'Escape') closePhone(); });

function escapeHtml(str) {
  const div = document.createElement('div');
  div.textContent = String(str);
  return div.innerHTML;
}
