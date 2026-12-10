const wrap = document.getElementById('speedo');

window.addEventListener('message', (e) => {
  const { action, data } = e.data;
  if (action === 'show') wrap.classList.remove('hidden');
  else if (action === 'hide') wrap.classList.add('hidden');
  else if (action === 'update') {
    document.getElementById('s-value').textContent = data.speed;
    document.getElementById('s-gear').textContent = data.gear > 0 ? data.gear : 'N';
    document.getElementById('s-fuel').style.width = `${data.fuel}%`;
    document.getElementById('s-engine').style.width = `${data.engine}%`;
    document.getElementById('s-lock').textContent = data.locked ? '🔒' : '🔓';
    document.getElementById('s-fuel').style.background = data.fuel < 15 ? 'var(--error)' : 'var(--accent)';
    document.getElementById('s-engine').style.background = data.engine < 25 ? 'var(--error)' : 'var(--accent)';
  }
});
