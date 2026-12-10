const overlay = document.getElementById('input-overlay');
const field = document.getElementById('in-field');
let inputType = 'text';

function post(name, data = {}) {
  return fetch(`https://${GetParentResourceName()}/${name}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(data),
  }).catch(() => {});
}

window.addEventListener('message', (e) => {
  const { action, data } = e.data;
  if (action === 'open') {
    inputType = data.type || 'text';
    document.getElementById('in-title').textContent = data.title || 'Saisie';
    document.getElementById('in-subtitle').textContent = data.subtitle || '';
    field.placeholder = data.placeholder || '';
    field.type = inputType === 'number' ? 'number' : 'text';
    field.maxLength = inputType === 'number' ? 12 : (data.max || 256);
    document.getElementById('in-submit').textContent = data.button || 'Valider';
    field.value = '';
    overlay.classList.remove('hidden');
    setTimeout(() => field.focus(), 50);
  }
});

document.getElementById('in-submit').addEventListener('click', () => {
  post('submit', { value: field.value });
  overlay.classList.add('hidden');
});
document.getElementById('in-cancel').addEventListener('click', () => {
  post('close');
  overlay.classList.add('hidden');
});
document.addEventListener('keydown', (e) => {
  if (overlay.classList.contains('hidden')) return;
  if (e.key === 'Enter') { post('submit', { value: field.value }); overlay.classList.add('hidden'); }
  if (e.key === 'Escape') { post('close'); overlay.classList.add('hidden'); }
});
