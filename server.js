const express = require("express");
const app = express();
app.use(express.json({ limit: "1mb" }));

app.use((req, res, next) => {
  res.setHeader("Access-Control-Allow-Origin", "*");
  res.setHeader("Access-Control-Allow-Headers", "Content-Type");
  res.setHeader("Access-Control-Allow-Methods", "GET, POST, OPTIONS");
  if (req.method === "OPTIONS") return res.sendStatus(204);
  next();
});

app.get("/health", (req, res) => res.json({ ok: true }));

app.post("/tutor", async (req, res) => {
  const question = String((req.body && req.body.question) || "").trim();
  if (!question) return res.status(400).json({ error: "Question khali hai" });
  if (!process.env.ANTHROPIC_API_KEY) {
    return res.status(500).json({ error: "Server mein ANTHROPIC_API_KEY set nahi hai" });
  }

  try {
    const r = await fetch("https://api.anthropic.com/v1/messages", {
      method: "POST",
      headers: {
        "content-type": "application/json",
        "x-api-key": process.env.ANTHROPIC_API_KEY,
        "anthropic-version": "2023-06-01",
      },
      body: JSON.stringify({
        model: "claude-haiku-5-5",
        max_tokens: 800,
        system:
          "You are a friendly math tutor for school students. Explain step by step, in simple English with short sentences. Keep answers short. If the student writes in Roman Urdu, you may add a short Urdu explanation.",
        messages: [{ role: "user", content: question }],
      }),
    });

    const data = await r.json();
    if (!r.ok) {
      return res.status(502).json({ error: (data.error && data.error.message) || "AI error" });
    }

    const answer = (data.content || [])
      .filter((b) => b.type === "text")
      .map((b) => b.text)
      .join("\n");
    res.json({ answer });
  } catch (e) {
    res.status(500).json({ error: "Server error: " + e.message });
  }
});

const port = process.env.PORT || 3000;
app.listen(port, "0.0.0.0", () => console.log("Running on port " + port));
