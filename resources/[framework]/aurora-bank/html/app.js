let bankData = null;

function post(name, data = {}) {
  return fetch(`https://${GetParentResourceName()}/${name}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(data),
  }).catch(() => {});
}

const typeLabels = {
  deposit: 'Dépôt', withdraw: 'Retrait', transfer: 'Virement',
  salary: 'Salaire', bill: 'Facture', purchase: 'Achat', sale: 'Vente', other: 'Opération',
};

window.addEventListener('message', (e) => {
  const { action, data } = e.data;
  if (action === 'show') {
    bankData = data;
    document.getElementById('b-balance').textContent = format(data.balance || 0);
    render();
    document.getElementById('bank').classList.remove('hidden');
  }
});

function render() {
  const bills = document.getElementById('b-bills');
  bills.innerHTML = (bankData.bills || []).length === 0
    ? '<div class="b-row"><small>Aucune facture impayée</small></div>'
    : '';
  (bankData.bills || []).forEach((b) => {
    const el = document.createElement('div');
    el.className = 'b-row';
    el.innerHTML = `<div>${escapeHtml(b.sender_name)}<br><small>${escapeHtml(b.reason || '')}</small></div>
      <div style="display:flex;gap:8px;align-items:center"><span class="amount neg">${format(b.amount)}</span>
      <button class="btn">Payer</button></div>`;
    el.querySelector('button').addEventListener('click', () => post('payBill', { id: b.id }));
    bills.appendChild(el);
  });
  const hist = document.getElementById('b-history');
  hist.innerHTML = (bankData.history || []).length === 0
    ? '<div class="b-row"><small>Aucune opération</small></div>'
    : '';
  (bankData.history || []).forEach((t) => {
    const el = document.createElement('div');
    el.className = 'b-row';
    const pos = t.amount >= 0;
    el.innerHTML = `<div>${escapeHtml(t.label || typeLabels[t.type] || t.type)}<br><small>${escapeHtml(String(t.created_at || ''))}</small></div>
      <span class="amount ${pos ? 'pos' : 'neg'}">${pos ? '+' : ''}${format(t.amount)}</span>`;
    hist.appendChild(el);
  });
}

document.getElementById('btn-deposit').addEventListener('click', () => {
  const v = document.getElementById('b-deposit').value;
  if (v) post('deposit', { amount: v });
});
document.getElementById('btn-withdraw').addEventListener('click', () => {
  const v = document.getElementById('b-withdraw').value;
  if (v) post('withdraw', { amount: v });
});
document.getElementById('btn-transfer').addEventListener('click', () => {
  const v = document.getElementById('b-transfer').value;
  if (v) post('transfer', { amount: v });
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
