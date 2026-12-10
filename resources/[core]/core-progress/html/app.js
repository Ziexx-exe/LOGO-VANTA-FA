const wrap = document.getElementById('progress');
const label = document.getElementById('label');
const fill = document.getElementById('fill');

window.addEventListener('message', (e) => {
  const { action, data } = e.data;
  if (action === 'start') {
    label.textContent = data.label || 'En cours…';
    wrap.classList.remove('hidden');
    fill.style.transition = `width ${data.duration}ms linear`;
    fill.style.width = '0%';
    requestAnimationFrame(() => requestAnimationFrame(() => { fill.style.width = '100%'; }));
  } else if (action === 'stop') {
    wrap.classList.add('hidden');
    fill.style.transition = 'none';
    fill.style.width = '0%';
  }
});
