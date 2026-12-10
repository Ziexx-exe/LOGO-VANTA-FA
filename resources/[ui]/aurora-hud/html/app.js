const hud = document.getElementById('hud');

function fmt(n) {
  return '$' + Math.round(n).toString().replace(/\B(?=(\d{3})+(?!\d))/g, ' ');
}

window.addEventListener('message', (e) => {
  const { action, data } = e.data;
  if (action === 'vitals') {
    document.getElementById('v-health').style.width = `${Math.min(100, data.health * 100)}%`;
    document.getElementById('v-armor').style.width = `${Math.min(100, data.armor * 100)}%`;
    document.getElementById('v-stamina').style.width = `${Math.min(100, data.stamina * 100)}%`;
  } else if (action === 'money') {
    document.getElementById('m-cash').textContent = fmt(data.cash || 0);
    document.getElementById('m-bank').textContent = fmt(data.bank || 0);
  } else if (action === 'identity') {
    document.getElementById('i-name').textContent = data.name || '—';
    document.getElementById('i-job').textContent = data.job || '—';
  } else if (action === 'toggle') {
    hud.classList.toggle('off', !data.visible);
  }
});
