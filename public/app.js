async function sendAction(actionName) {
    const response = await fetch(`/api/action?name=${actionName}`);
    const data = await response.json();

    document.getElementById('hp-val').textContent = data.health;
    document.getElementById('gold-val').textContent = data.gold;
    document.getElementById('scene-title').textContent = data.title;
    document.getElementById('scene-story').textContent = data.story;

    const choicesBox = document.getElementById('choices-container');
    choicesBox.innerHTML = '';
    data.choices.forEach(choice => {
        const btn = document.createElement('button');
        btn.className = 'choice-btn';
        btn.textContent = `→ ${choice.label}`;
        btn.onclick = () => sendAction(choice.id);
        choicesBox.appendChild(btn);
    });

    const invBox = document.getElementById('inventory-list');
    invBox.innerHTML = '';
    data.inventory.forEach(item => {
        const span = document.createElement('span');
        span.className = 'inv-tag';
        span.textContent = item;
        invBox.appendChild(span);
    });
}

window.onload = () => sendAction('start');