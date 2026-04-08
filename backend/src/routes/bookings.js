import express from "express";
import { z } from "zod";
import { prisma } from "../db.js";
import { requireAuth } from "../auth.js";

export const router = express.Router();

router.get("/", requireAuth, async (req, res) => {
  const userId = req.user.sub;
  const bookings = await prisma.booking.findMany({
    where: { userId },
    orderBy: { createdAt: "desc" }
  });
  return res.json(
    bookings.map((b) => ({
      id: b.id,
      therapistId: b.therapistId,
      userId: b.userId,
      reason: b.reason,
      sessionDate: b.sessionDate,
      sessionTime: b.sessionTime,
      price: b.price,
      status: b.status,
      paymentStatus: b.paymentStatus,
      meetingId: b.meetingId,
      meetUrl: b.meetUrl
    }))
  );
});

router.post("/", requireAuth, async (req, res) => {
  const schema = z.object({
    therapistId: z.string().min(1),
    reason: z.string().min(3),
    sessionDate: z.coerce.date(),
    sessionTime: z.string().min(1),
    price: z.number().nonnegative()
  });
  const parsed = schema.safeParse(req.body);
  if (!parsed.success) return res.status(400).json({ error: "Invalid payload" });

  const userId = req.user.sub;

  const booking = await prisma.booking.create({
    data: {
      therapistId: parsed.data.therapistId,
      userId,
      reason: parsed.data.reason,
      sessionDate: parsed.data.sessionDate,
      sessionTime: parsed.data.sessionTime,
      price: parsed.data.price,
      status: "PENDING"
    }
  });

  const paymentUrl = `${req.protocol}://${req.get("host")}/payments/demo/${booking.id}?user=${encodeURIComponent(String(req.user.name ?? "User"))}`;

  return res.status(201).json({
    id: booking.id,
    therapistId: booking.therapistId,
    userId: booking.userId,
    reason: booking.reason,
    sessionDate: booking.sessionDate,
    sessionTime: booking.sessionTime,
    price: booking.price,
    status: booking.status,
    paymentStatus: booking.paymentStatus,
    paymentUrl
  });
});

