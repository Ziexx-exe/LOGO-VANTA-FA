const wrap = document.getElementById('death');
const timer = document.getElementById('d-timer');
const btn = document.getElementById('d-respawn');

function post(name, data = {}) {
  return fetch(`https://${GetParentResourceName()}/${name}`, {
    method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(data),
  }).catch(() => {});
}

window.addEventListener('message', (e) => {
  const { action, data } = e.data;
  if (action === 'death') {
    document.getElementById('d-hospital').textContent = data.hospital || 'En attente de secours…';
    let remaining = 15;
    btn.disabled = true;
    btn.textContent = 'Attendre…';
    timer.textContent = remaining;
    wrap.classList.remove('hidden');
    const iv = setInterval(() => {
      remaining -= 1;
      timer.textContent = Math.max(0, remaining);
      if (remaining <= 0) {
        clearInterval(iv);
        btn.disabled = false;
        btn.textContent = 'Se rendre à l\'hôpital';
      }
    }, 1000);
  } else if (action === 'canRespawn') {
    btn.disabled = false;
    btn.textContent = 'Se rendre à l\'hôpital';
  } else if (action === 'hide') {
    wrap.classList.add('hidden');
  }
});

btn.addEventListener('click', () => { if (!btn.disabled) post('respawn'); });
