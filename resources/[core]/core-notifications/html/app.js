const container = document.getElementById('notifications');
const icons = {
  success: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4"><path d="M20 6L9 17l-5-5"/></svg>',
  error: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4"><path d="M18 6L6 18M6 6l12 12"/></svg>',
  warning: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4"><path d="M12 9v4m0 4h.01M10.3 3.9L1.8 18a2 2 0 001.7 3h17a2 2 0 001.7-3L13.7 3.9a2 2 0 00-3.4 0z"/></svg>',
  info: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4"><circle cx="12" cy="12" r="10"/><path d="M12 16v-4m0-4h.01"/></svg>',
};
const sounds = {
  success: 'NOTE_PICK',
  error: 'ERROR',
  warning: 'CHECKPOINT_PERFECT',
  info: 'SELECT',
};

function playSound(type) {
  if (typeof GetParentResourceName !== 'function') return;
  fetch(`https://${GetParentResourceName()}/sound`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ sound: sounds[type] || 'SELECT' }),
  }).catch(() => {});
}

window.addEventListener('message', (event) => {
  const { action, data } = event.data;
  if (action === 'notify') showNotification(data);
});

function showNotification(data) {
  const el = document.createElement('div');
  el.className = `notif ${data.type || 'info'}`;
  el.innerHTML = `
    <div class="notif-icon">${icons[data.type] || icons.info}</div>
    <div class="notif-body">
      <div class="notif-title">${escapeHtml(data.title || '')}</div>
      <div class="notif-text">${escapeHtml(data.text || '')}</div>
    </div>
    <div class="notif-progress"><span style="animation-duration:${data.duration || 4000}ms"></span></div>`;
  container.appendChild(el);
  if (data.sound) playSound(data.type);
  requestAnimationFrame(() => el.classList.add('visible'));
  const timeout = setTimeout(() => dismiss(el), data.duration || 4000);
  el.addEventListener('click', () => { clearTimeout(timeout); dismiss(el); });
  while (container.children.length > 6) dismiss(container.children[0]);
}

function dismiss(el) {
  if (!el || el.classList.contains('leaving')) return;
  el.classList.add('leaving');
  setTimeout(() => el.remove(), 300);
}

function escapeHtml(str) {
  const div = document.createElement('div');
  div.textContent = String(str);
  return div.innerHTML;
}
