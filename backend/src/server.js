import express from "express";
import cors from "cors";
import dotenv from "dotenv";
import path from "path";

import { router as authRouter } from "./routes/auth.js";
import { router as therapistsRouter } from "./routes/therapists.js";
import { router as moodRouter } from "./routes/moods.js";
import { router as sessionsRouter } from "./routes/sessions.js";
import { router as bookingsRouter } from "./routes/bookings.js";
import { router as aiRouter } from "./routes/ai.js";
import { router as paymentsRouter } from "./routes/payments.js";

dotenv.config();

const app = express();

app.use(
  cors({
    origin: process.env.CORS_ORIGIN ?? "*",
    credentials: false
  })
);
app.use(express.json({ limit: "1mb" }));

const botExpressionsDir =
  process.env.BOT_EXPRESSIONS_DIR ||
  "/Users/medasanibharathreddy41gmail.com/Documents/app-heyattrangi/public/bot_expressions";
app.use("/bot_expressions", express.static(path.resolve(botExpressionsDir)));

app.get("/health", (_req, res) => res.json({ ok: true }));

app.use("/auth", authRouter);
app.use("/therapists", therapistsRouter);
app.use("/moods", moodRouter);
app.use("/sessions", sessionsRouter);
app.use("/bookings", bookingsRouter);
app.use("/payments", paymentsRouter);
app.use("/ai", aiRouter);

// Basic error handler
app.use((err, _req, res, _next) => {
  console.error(err);
  res.status(500).json({ error: "Internal server error" });
});

const port = Number(process.env.PORT ?? 8080);
app.listen(port, () => {
  console.log(`API listening on :${port}`);
});

