import express from "express";
import { prisma } from "../db.js";

export const router = express.Router();

router.get("/demo/:bookingId", async (req, res) => {
  const { bookingId } = req.params;
  const user = String(req.query.user ?? "User");
  const confirmUrl = `/payments/demo/${bookingId}/confirm?user=${encodeURIComponent(user)}`;

  res.setHeader("Content-Type", "text/html; charset=utf-8");
  return res.send(`
<!doctype html>
<html>
  <head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Dummy Payment</title>
    <style>
      body { font-family: -apple-system, Arial, sans-serif; margin: 0; background: #f4f7f9; }
      .wrap { max-width: 420px; margin: 60px auto; background: #fff; border-radius: 14px; padding: 24px; box-shadow: 0 8px 24px rgba(0,0,0,.08);}
      h1 { margin-top: 0; font-size: 24px; }
      .btn { display:block; text-align:center; margin-top:16px; padding:12px 14px; background:#0f766e; color:#fff; border-radius:10px; text-decoration:none; font-weight:600;}
      .muted { color:#667085; font-size:14px; }
    </style>
  </head>
  <body>
    <div class="wrap">
      <h1>Dummy Payment</h1>
      <p class="muted">Booking ID: ${bookingId}</p>
      <p>This is a demo payment page. Click below to simulate successful payment and generate your meeting room.</p>
      <a class="btn" href="${confirmUrl}">Pay Now (Demo)</a>
    </div>
  </body>
</html>`);
});

router.get("/demo/:bookingId/confirm", async (req, res) => {
  const { bookingId } = req.params;
  const user = String(req.query.user ?? "User");

  const booking = await prisma.booking.findUnique({ where: { id: bookingId } });
  if (!booking) return res.status(404).send("Booking not found");

  const meetingId = booking.meetingId ?? `meet_${booking.id.slice(-8)}`;
  const meetUrl = `https://meet-heyattrangi.vercel.app/${meetingId}/lobby?user=${encodeURIComponent(user)}`;

  await prisma.booking.update({
    where: { id: booking.id },
    data: {
      status: "CONFIRMED",
      paymentStatus: "PAID",
      meetingId,
      meetUrl
    }
  });

  const existingSession = await prisma.session.findFirst({ where: { userId: booking.userId, therapistId: booking.therapistId, date: booking.sessionDate } });
  if (!existingSession) {
    await prisma.session.create({
      data: {
        therapistId: booking.therapistId,
        userId: booking.userId,
        date: booking.sessionDate,
        time: booking.sessionTime,
        status: "upcoming",
        sessionLink: meetUrl,
        channelName: meetingId
      }
    });
  }

  return res.redirect(meetUrl);
});

