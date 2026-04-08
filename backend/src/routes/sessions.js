import express from "express";
import { prisma } from "../db.js";
import { requireAuth } from "../auth.js";

export const router = express.Router();

router.get("/", requireAuth, async (req, res) => {
  const userId = req.user.sub;
  const sessions = await prisma.session.findMany({
    where: { userId },
    orderBy: { date: "desc" }
  });

  const therapistIds = [...new Set(sessions.map((s) => s.therapistId))];
  const [therapists, doctors] = await Promise.all([
    prisma.therapist.findMany({ where: { id: { in: therapistIds } } }),
    prisma.doctor.findMany({ where: { id: { in: therapistIds } } })
  ]);

  const therapistMap = new Map(therapists.map((t) => [t.id, t.name]));
  const doctorMap = new Map(doctors.map((d) => [d.id, d.fullName ?? "Doctor"]));

  // Match Swift model keys exactly
  return res.json(
    sessions.map((s) => ({
      id: s.id,
      therapistName: therapistMap.get(s.therapistId) ?? doctorMap.get(s.therapistId) ?? "Therapist",
      therapistId: s.therapistId,
      date: s.date,
      time: s.time,
      status: s.status,
      sessionLink: s.sessionLink,
      channelName: s.channelName
    }))
  );
});

