import express from "express";
import { z } from "zod";
import { requireAuth } from "../auth.js";

export const router = express.Router();

router.post("/chat", requireAuth, async (req, res) => {
  const schema = z.object({
    session_id: z.string().min(1).optional(),
    message: z.string().min(1)
  });
  const parsed = schema.safeParse(req.body);
  if (!parsed.success) return res.status(400).json({ error: "Invalid payload" });

  const upstreamBase = process.env.PRAGYA_UPSTREAM_BASE?.trim();
  if (upstreamBase) {
    try {
      const upstream = await fetch(`${upstreamBase}/chat`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          session_id: parsed.data.session_id?.trim() || `patient_${req.user.sub}`,
          message: parsed.data.message
        })
      });

      const text = await upstream.text();
      if (!upstream.ok) {
        return res.status(upstream.status >= 400 ? upstream.status : 502).json({
          error: text || "Upstream chat request failed"
        });
      }

      try {
        const data = JSON.parse(text);
        return res.json({ reply: data.reply ?? "I am here with you." });
      } catch {
        return res.status(502).json({ error: "Invalid upstream response" });
      }
    } catch (error) {
      console.error(error);
      return res.status(502).json({ error: "AI upstream unavailable" });
    }
  }

  return res.json({ reply: "AI upstream not configured. Set PRAGYA_UPSTREAM_BASE." });
});

router.post("/summary", requireAuth, async (req, res) => {
  const schema = z.object({
    session_id: z.string().min(1).optional()
  });
  const parsed = schema.safeParse(req.body);
  if (!parsed.success) return res.status(400).json({ error: "Invalid payload" });

  const upstreamBase = process.env.PRAGYA_UPSTREAM_BASE?.trim();
  if (upstreamBase) {
    try {
      const sessionId = parsed.data.session_id?.trim() || `patient_${req.user.sub}`;
      const upstream = await fetch(`${upstreamBase}/summary`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ session_id: sessionId })
      });

      const text = await upstream.text();
      if (!upstream.ok) {
        return res.status(upstream.status >= 400 ? upstream.status : 502).json({
          error: text || "Upstream summary request failed"
        });
      }

      try {
        const data = JSON.parse(text);
        return res.json({ report: typeof data.report === "string" ? data.report : "No summary returned." });
      } catch {
        return res.status(502).json({ error: "Invalid upstream response" });
      }
    } catch (error) {
      console.error(error);
      return res.status(502).json({ error: "AI upstream unavailable" });
    }
  }

  return res.json({ report: "AI upstream not configured. Set PRAGYA_UPSTREAM_BASE." });
});

