let API_URL = "API_URL_PLACEHOLDER";

const chatDiv = document.getElementById("chat");
const conversationInput = document.getElementById("conversationId");

function generateId() {
  return Math.floor(1000 + Math.random() * 9000).toString();
}

async function loadConversations() {
  try {
    const res = await fetch(API_URL + "/conversations");
    if (!res.ok) throw new Error("Backend unavailable");

    const data = await res.json();

    conversationInput.innerHTML = "";

    data.forEach(id => {
      const option = document.createElement("option");
      option.value = id;
      option.textContent = id;
      conversationInput.appendChild(option);
    });

    if (data.length > 0) {
      conversationInput.value = data[0];
      loadHistory();
    }

  } catch (err) {
    console.error(err);
    chatDiv.innerHTML = "<p>Backend not ready</p>";
  }
}

function newConversation() {
  const id = generateId();

  const option = document.createElement("option");
  option.value = id;
  option.textContent = id;

  conversationInput.appendChild(option);
  conversationInput.value = id;

  chatDiv.innerHTML = "";
}

function addMessage(role, text) {
  const div = document.createElement("div");
  div.className = "message " + role;
  div.innerText = text;
  chatDiv.appendChild(div);
  chatDiv.scrollTop = chatDiv.scrollHeight;
}

async function sendMessage() {
  const messageInput = document.getElementById("message");
  const message = messageInput.value;
  const conversationId = conversationInput.value;

  if (!message || !conversationId) return;

  addMessage("user", message);
  messageInput.value = "";

  try {
    const res = await fetch(API_URL + "/chat", {
      method: "POST",
      headers: {
        "Content-Type": "application/json"
      },
      body: JSON.stringify({
        message,
        conversationId
      })
    });

    const data = await res.json();

    addMessage("bot", data.reply);

  } catch (err) {
    console.error(err);
    addMessage("bot", "Error contacting backend");
  }
}

async function loadHistory() {
  const conversationId = conversationInput.value;

  if (!conversationId) return;

  chatDiv.innerHTML = "";

  try {
    const res = await fetch(API_URL + "/history/" + conversationId);
    const data = await res.json();

    data.forEach(msg => {
      addMessage(msg.role === "user" ? "user" : "bot", msg.content);
    });

  } catch (err) {
    console.error(err);
  }
}

loadConversations();
