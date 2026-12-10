let players = [];
let selected = null;

function post(name, data = {}) {
  return fetch(`https://${GetParentResourceName()}/${name}`, {
    method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(data),
  }).catch(() => {});
}

function fmt(n) {
  return '$' + Math.round(n || 0).toString().replace(/\B(?=(\d{3})+(?!\d))/g, ' ');
}

window.addEventListener('message', (e) => {
  const { action, data } = e.data;
  if (action === 'show') {
    players = data.players || [];
    document.getElementById('a-count').textContent = `${players.length} joueur(s) en ligne`;
    renderList();
    document.getElementById('admin').classList.remove('hidden');
  } else if (action === 'sanctions') {
    renderSanctions(data || []);
  } else if (action === 'closeSpectate') {
    const ov = document.getElementById('a-spectate-overlay');
    if (ov) ov.classList.add('hidden');
  }
});

function renderList() {
  const list = document.getElementById('a-list');
  list.innerHTML = '';
  players.forEach((p) => {
    const el = document.createElement('div');
    el.className = 'a-player' + (selected && selected.id === p.id ? ' selected' : '');
    el.innerHTML = `<div><div class="name">${escapeHtml(p.name)}</div>
      <div class="meta">${escapeHtml(p.job)} — ${p.group}</div></div>
      <span class="id">${p.id}</span>`;
    el.addEventListener('click', () => { selected = p; renderList(); renderDetail(); });
    list.appendChild(el);
  });
}

function renderDetail() {
  const detail = document.getElementById('a-detail');
  if (!selected) return;
  detail.innerHTML = `
    <h3>${escapeHtml(selected.name)} <small style="color:var(--accent)">#${selected.id}</small></h3>
    <div class="sub">${escapeHtml(selected.license)}</div>
    <div class="a-actions">
      <button class="btn ghost" data-act="goto">Téléporter vers</button>
      <button class="btn ghost" data-act="bring">Ramener</button>
      <button class="btn ghost" data-act="spectate">Spectate</button>
      <button class="btn ghost" data-act="heal">Heal</button>
      <button class="btn ghost" data-act="revive">Revive</button>
      <button class="btn ghost" data-act="freeze">Freeze</button>
      <button class="btn danger" data-act="kick">Kick</button>
      <button class="btn danger" data-act="warn">Warn</button>
      <button class="btn danger" data-act="ban">Ban (24h)</button>
      <button class="btn ghost" data-act="sanctions">Sanctions</button>
    </div>
    <div class="a-col-title">Argent (+ / -)</div>
    <div class="a-money">
      <input class="input" id="a-amount" type="number" placeholder="Montant (négatif pour retirer)">
      <button class="btn" id="a-money-cash">Cash</button>
      <button class="btn" id="a-money-bank">Banque</button>
    </div>
    <div class="a-col-title">Permissions</div>
    <div class="a-money">
      <select class="input" id="a-group">
        <option value="player">Joueur</option>
        <option value="moderator">Modérateur</option>
        <option value="admin">Administrateur</option>
      </select>
      <button class="btn" id="a-setgroup">Appliquer</button>
    </div>`;
  detail.querySelectorAll('[data-act]').forEach((b) => {
    b.addEventListener('click', () => {
      const act = b.dataset.act;
      if (act === 'kick' || act === 'warn' || act === 'ban') {
        const reason = prompt('Raison :');
        if (reason === null) return;
        post('action', { action: act, target: selected.id, value: { reason, duration: act === 'ban' ? 24 : 0 } });
      } else if (act === 'sanctions') {
        post('sanctions', { license: selected.license });
        document.getElementById('a-sanctions-panel').classList.remove('hidden');
      } else if (act === 'freeze') {
        post('action', { action: 'freeze', target: selected.id, value: { state: true } });
      } else {
        post('action', { action: act, target: selected.id });
      }
    });
  });
  document.getElementById('a-money-cash').addEventListener('click', () => sendMoney('cash'));
  document.getElementById('a-money-bank').addEventListener('click', () => sendMoney('bank'));
  document.getElementById('a-setgroup').addEventListener('click', () => {
    post('action', { action: 'permissions', target: selected.id, value: { group: document.getElementById('a-group').value } });
  });
}

function sendMoney(account) {
  const amount = parseInt(document.getElementById('a-amount').value, 10);
  if (!amount || amount === 0) return;
  post('action', { action: 'money', target: selected.id, value: { amount, account } });
}

function renderSanctions(rows) {
  const el = document.getElementById('a-sanctions');
  el.innerHTML = rows.length === 0 ? '<div class="a-sanction"><span>Aucune sanction</span></div>' : '';
  rows.forEach((s) => {
    const div = document.createElement('div');
    div.className = `a-sanction ${s.type}`;
    div.innerHTML = `<b>${s.type}</b> ${escapeHtml(s.reason || '')}<span>— ${escapeHtml(s.staff)} — ${escapeHtml(String(s.created_at || ''))}</span>`;
    el.appendChild(div);
  });
}

function closePanel() {
  document.getElementById('admin').classList.add('hidden');
  document.getElementById('a-sanctions-panel').classList.add('hidden');
  selected = null;
  post('close');
}

document.getElementById('a-close').addEventListener('click', closePanel);
document.addEventListener('keydown', (e) => { if (e.key === 'Escape') closePanel(); });

function escapeHtml(str) {
  const div = document.createElement('div');
  div.textContent = String(str);
  return div.innerHTML;
}
