const express = require("express");
const cors = require("cors");
const { CosmosClient } = require("@azure/cosmos");

const app = express();

app.use(cors({
  origin: "*",
  methods: ["GET", "POST", "OPTIONS"],
  allowedHeaders: ["Content-Type"]
}));

app.use(express.json());

const client = new CosmosClient({
  endpoint: process.env.COSMOS_ENDPOINT,
  key: process.env.COSMOS_KEY
});

const database = client.database("chatdb");
const container = database.container("messages");

app.get("/", (req, res) => {
  res.send("Backend is running");
});

app.post("/chat", async (req, res) => {
  try {
    const { message, conversationId } = req.body;

    if (!conversationId) {
      return res.status(400).json({
        message: "conversationId is required"
      });
    }

    const response = await fetch("http://localhost:11434/api/generate", {
      method: "POST",
      headers: {
        "Content-Type": "application/json"
      },
      body: JSON.stringify({
        model: "phi",
        prompt: message,
        stream: false,
        options: {
          num_predict: 128
        }
      })
    });

    const data = await response.json();
    const reply = data.response;

    await container.items.create({
      id: `${Date.now()}-user`,
      conversationId: conversationId,
      role: "user",
      content: message
    });

    await container.items.create({
      id: `${Date.now()}-assistant`,
      conversationId: conversationId,
      role: "assistant",
      content: reply
    });

    res.json({
      conversationId: conversationId,
      reply: reply
    });

  } catch (err) {
    console.error(err);

    res.status(500).json({
      message: "Failed to process chat",
      error: err.message
    });
  }
});

app.get("/history/:conversationId", async (req, res) => {
  try {
    const { conversationId } = req.params;

    const query = {
      query: "SELECT * FROM c WHERE c.conversationId = @id ORDER BY c.id",
      parameters: [{ name: "@id", value: conversationId }]
    };

    const { resources } = await container.items.query(query).fetchAll();

    res.json(resources);

  } catch (err) {
    console.error(err);

    res.status(500).json({
      message: "Failed to fetch history",
      error: err.message
    });
  }
});

app.get("/conversations", async (req, res) => {
  try {
    const query = {
      query: "SELECT DISTINCT c.conversationId FROM c"
    };

    const { resources } = await container.items.query(query).fetchAll();

    const ids = resources.map(r => r.conversationId);

    res.json(ids);

  } catch (err) {
    console.error(err);

    res.status(500).json({
      message: "Failed to fetch conversations",
      error: err.message
    });
  }
});

app.listen(3000, "0.0.0.0", () => {
  console.log("Backend running on port 3000");
});
