const log = document.getElementById('chatlog');
const box = document.getElementById('chatbox');
const input = document.getElementById('chat-input');

function post(name, data = {}) {
  return fetch(`https://${GetParentResourceName()}/${name}`, {
    method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(data),
  }).catch(() => {});
}

window.addEventListener('message', (e) => {
  const { action, data } = e.data;
  if (action === 'message') addMessage(data);
  else if (action === 'open') {
    box.classList.remove('hidden');
    setTimeout(() => input.focus(), 30);
  }
});

function addMessage(msg) {
  const el = document.createElement('div');
  el.className = `chat-msg ${msg.kind || 'global'}`;
  const author = document.createElement('span');
  author.className = 'author';
  author.textContent = msg.author || '';
  el.appendChild(author);
  el.appendChild(document.createTextNode(msg.text || ''));
  log.appendChild(el);
  while (log.children.length > 12) log.removeChild(log.firstChild);
  setTimeout(() => { el.style.transition = 'opacity 1s'; el.style.opacity = '0.15'; }, 12000);
}

input.addEventListener('keydown', (e) => {
  e.stopPropagation();
  if (e.key === 'Enter' && input.value.trim()) {
    post('send', { text: input.value });
    input.value = '';
    box.classList.add('hidden');
  } else if (e.key === 'Escape') {
    post('focusRelease');
    box.classList.add('hidden');
  }
});
