import express from "express";
import { z } from "zod";
import { prisma } from "../db.js";
import { requireAuth } from "../auth.js";

export const router = express.Router();

router.get("/", requireAuth, async (req, res) => {
  const userId = req.user.sub;
  const moods = await prisma.moodEntry.findMany({
    where: { userId },
    orderBy: { date: "desc" }
  });

  return res.json(
    moods.map((m) => ({
      id: m.id,
      moodScore: m.moodScore,
      moodKey: m.moodKey ?? null,
      emotionTags: m.emotionTags,
      note: m.note,
      date: m.date,
      energyLevel: m.energyLevel ?? null,
      stressLevel: m.stressLevel ?? null,
      sleepQuality: m.sleepQuality ?? null
    }))
  );
});

router.post("/", requireAuth, async (req, res) => {
  const schema = z.object({
    moodScore: z.number().int().min(1).max(10),
    moodKey: z.enum(["VERY_BAD", "BAD", "NEUTRAL", "GOOD", "GREAT"]).optional(),
    emotionTags: z.array(z.string()).default([]),
    note: z.string().default(""),
    date: z.coerce.date().optional(),
    energyLevel: z.number().int().min(1).max(10).optional(),
    stressLevel: z.number().int().min(1).max(10).optional(),
    sleepQuality: z.number().int().min(1).max(10).optional()
  });
  const parsed = schema.safeParse(req.body);
  if (!parsed.success) return res.status(400).json({ error: "Invalid payload" });

  const userId = req.user.sub;
  const created = await prisma.moodEntry.create({
    data: {
      userId,
      moodScore: parsed.data.moodScore,
      moodKey: parsed.data.moodKey ?? null,
      emotionTags: parsed.data.emotionTags,
      note: parsed.data.note,
      date: parsed.data.date ?? new Date(),
      energyLevel: parsed.data.energyLevel ?? null,
      stressLevel: parsed.data.stressLevel ?? null,
      sleepQuality: parsed.data.sleepQuality ?? null
    }
  });

  return res.status(201).json({
    id: created.id,
    moodScore: created.moodScore,
    moodKey: created.moodKey ?? null,
    emotionTags: created.emotionTags,
    note: created.note,
    date: created.date,
    energyLevel: created.energyLevel ?? null,
    stressLevel: created.stressLevel ?? null,
    sleepQuality: created.sleepQuality ?? null
  });
});

