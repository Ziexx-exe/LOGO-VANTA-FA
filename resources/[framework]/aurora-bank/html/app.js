let bankData = null;

function post(name, data = {}) {
  return fetch(`https://${GetParentResourceName()}/${name}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(data),
  }).catch(() => {});
}

const typeLabels = {
  deposit: { label: 'Dépôt', icon: '⬇' },
  withdraw: { label: 'Retrait', icon: '⬆' },
  transfer: { label: 'Virement', icon: '⇄' },
  salary: { label: 'Salaire', icon: '💼' },
  bill: { label: 'Facture', icon: '🧾' },
  purchase: { label: 'Achat', icon: '🛒' },
  sale: { label: 'Vente', icon: '🤝' },
  other: { label: 'Opération', icon: '✦' },
};

window.addEventListener('message', (e) => {
  const { action, data } = e.data;
  if (action === 'show') {
    bankData = data;
    document.getElementById('b-balance').textContent = format(data.balance || 0);
    document.getElementById('bk-cash').textContent = format(data.cash || 0);
    render();
    document.getElementById('bank').classList.remove('hidden');
    switchTab('overview');
  }
});

/* Onglets */
function switchTab(name) {
  document.querySelectorAll('.bk-nav-item').forEach((el) => {
    el.classList.toggle('active', el.dataset.tab === name);
  });
  document.querySelectorAll('.bk-tab').forEach((el) => {
    el.classList.toggle('active', el.id === 'tab-' + name);
  });
}
document.querySelectorAll('.bk-nav-item').forEach((el) => {
  el.addEventListener('click', () => switchTab(el.dataset.tab));
});

function render() {
  const bills = bankData.bills || [];
  const hist = bankData.history || [];

  document.getElementById('bk-count-hist').textContent = hist.length;
  document.getElementById('bk-count-bills').textContent = bills.length;
  const billsTotal = bills.reduce((sum, b) => sum + (Number(b.amount) || 0), 0);
  document.getElementById('bk-bills-total').textContent = '-' + format(billsTotal);

  const billsEl = document.getElementById('b-bills');
  billsEl.innerHTML = bills.length === 0 ? '<div class="bk-empty">Aucune facture impayée 🎉</div>' : '';
  bills.forEach((b) => {
    const el = document.createElement('div');
    el.className = 'bk-row';
    el.innerHTML = `<div class="bk-ico">🧾</div>
      <div class="bk-info">
        <div class="bk-label">${escapeHtml(b.sender_name || 'Émetteur inconnu')}</div>
        <div class="bk-date">${escapeHtml(b.reason || 'Sans motif')}</div>
      </div>
      <span class="bk-amount neg">-${format(b.amount)}</span>
      <button class="btn">Payer</button>`;
    el.querySelector('button').addEventListener('click', () => {
      post('payBill', { id: b.id });
      el.style.opacity = '0.4';
      el.querySelector('button').disabled = true;
    });
    billsEl.appendChild(el);
  });

  const histEl = document.getElementById('b-history');
  histEl.innerHTML = hist.length === 0 ? '<div class="bk-empty">Aucune opération pour le moment</div>' : '';
  hist.forEach((t) => {
    const meta = typeLabels[t.type] || typeLabels.other;
    const pos = Number(t.amount) >= 0;
    const el = document.createElement('div');
    el.className = 'bk-row';
    el.innerHTML = `<div class="bk-ico">${meta.icon}</div>
      <div class="bk-info">
        <div class="bk-label">${escapeHtml(t.label || meta.label)}</div>
        <div class="bk-date">${escapeHtml(String(t.created_at || ''))}</div>
      </div>
      <span class="bk-amount ${pos ? 'pos' : 'neg'}">${pos ? '+' : '-'}${format(Math.abs(Number(t.amount) || 0))}</span>`;
    histEl.appendChild(el);
  });
}

document.getElementById('btn-deposit').addEventListener('click', () => {
  const v = document.getElementById('b-deposit').value;
  if (v && Number(v) > 0) { post('deposit', { amount: v }); document.getElementById('b-deposit').value = ''; }
});
document.getElementById('btn-withdraw').addEventListener('click', () => {
  const v = document.getElementById('b-withdraw').value;
  if (v && Number(v) > 0) { post('withdraw', { amount: v }); document.getElementById('b-withdraw').value = ''; }
});
document.getElementById('btn-transfer').addEventListener('click', () => {
  const v = document.getElementById('b-transfer').value;
  if (v && Number(v) > 0) { post('transfer', { amount: v }); document.getElementById('b-transfer').value = ''; }
});
document.getElementById('b-close').addEventListener('click', closeBank);
document.addEventListener('keydown', (e) => {
  if (e.key === 'Escape') closeBank();
});

function closeBank() {
  document.getElementById('bank').classList.add('hidden');
  post('close');
}

function format(n) {
  return '$' + Math.round(n).toString().replace(/\B(?=(\d{3})+(?!\d))/g, ' ');
}

function escapeHtml(str) {
  const div = document.createElement('div');
  div.textContent = String(str);
  return div.innerHTML;
}
