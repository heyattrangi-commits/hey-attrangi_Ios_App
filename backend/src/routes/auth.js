import express from "express";
import bcrypt from "bcryptjs";
import { z } from "zod";
import { prisma } from "../db.js";
import { signToken, requireAuth } from "../auth.js";
import { OAuth2Client } from "google-auth-library";

export const router = express.Router();

router.post("/signup", async (req, res) => {
  const schema = z.object({
    name: z.string().min(1),
    email: z.string().email(),
    password: z.string().min(8),
    role: z.enum(["PATIENT", "CAREGIVER", "DOCTOR", "ADMIN"]).default("PATIENT"),
    phone: z.string().optional(),
    age: z.coerce.number().int().positive().optional(),
    gender: z.string().optional()
  });

  const parsed = schema.safeParse(req.body);
  if (!parsed.success) return res.status(400).json({ error: "Invalid payload" });
  const { name, email, password, role, phone, age, gender } = parsed.data;

  const existing = await prisma.user.findUnique({ where: { email } });
  if (existing) return res.status(409).json({ error: "Email already in use" });

  const passwordHash = await bcrypt.hash(password, 10);
  const user = await prisma.user.create({
    data: { name, email, role, phone, age, gender, passwordHash, onboardingCompleted: false }
  });

  const token = signToken(user);
  return res.json({
    token,
    needsOnboarding: !user.onboardingCompleted,
    user: {
      id: user.id,
      name: user.name,
      email: user.email,
      role: user.role,
      onboardingCompleted: user.onboardingCompleted,
      phone: user.phone,
      age: user.age,
      gender: user.gender,
      profilePhoto: user.profilePhoto
    }
  });
});

router.post("/login", async (req, res) => {
  const schema = z.object({
    email: z.string().min(1), // Relaxed from .email() to support phone or email
    password: z.string().min(1)
  });

  const parsed = schema.safeParse(req.body);
  if (!parsed.success) return res.status(400).json({ error: "Invalid payload" });
  const { email: identifier, password } = parsed.data;

  // Search by email or phone
  const user = await prisma.user.findFirst({
    where: {
      OR: [
        { email: identifier },
        { phone: identifier }
      ]
    }
  });

  if (!user) return res.status(401).json({ error: "Invalid credentials" });

  if (!user.passwordHash) return res.status(401).json({ error: "Use Google sign-in for this account" });
  const ok = await bcrypt.compare(password, user.passwordHash);
  if (!ok) return res.status(401).json({ error: "Invalid credentials" });

  const token = signToken(user);
  return res.json({
    token,
    needsOnboarding: !user.onboardingCompleted,
    user: {
      id: user.id,
      name: user.name,
      email: user.email,
      role: user.role,
      onboardingCompleted: user.onboardingCompleted,
      phone: user.phone,
      age: user.age,
      gender: user.gender,
      profilePhoto: user.profilePhoto
    }
  });
});

router.post("/google", async (req, res) => {
  const schema = z.object({
    idToken: z.string().min(1)
  });
  const parsed = schema.safeParse(req.body);
  if (!parsed.success) return res.status(400).json({ error: "Invalid payload" });

  const webClientId = process.env.GOOGLE_CLIENT_ID;
  const iosClientId = process.env.GOOGLE_IOS_CLIENT_ID;
  if (!webClientId && !iosClientId) return res.status(500).json({ error: "Google client ID not configured" });

  const client = new OAuth2Client(webClientId ?? iosClientId);
  const audience = [webClientId, iosClientId].filter(Boolean);
  try {
    const ticket = await client.verifyIdToken({
      idToken: parsed.data.idToken,
      audience
    });

    const payload = ticket.getPayload();
    if (!payload?.sub || !payload.email) {
      return res.status(401).json({ error: "Invalid Google token" });
    }

    const googleSub = payload.sub;
    const email = payload.email;
    const name = payload.name ?? payload.given_name ?? "User";
    const profilePhoto = payload.picture ?? null;

    // Prefer linking by googleSub; fallback to email if already exists.
    let user =
      (await prisma.user.findFirst({ where: { googleSub } })) ??
      (await prisma.user.findUnique({ where: { email } }));

    if (!user) {
      user = await prisma.user.create({
        data: {
          name,
          email,
          googleSub,
          profilePhoto: profilePhoto ?? undefined,
          role: "PATIENT",
          onboardingCompleted: false,
          passwordHash: null
        }
      });
    } else {
      user = await prisma.user.update({
        where: { id: user.id },
        data: {
          name: user.name || name,
          googleSub: user.googleSub ?? googleSub,
          profilePhoto: user.profilePhoto ?? (profilePhoto ?? undefined)
        }
      });
    }

    const token = signToken(user);
    return res.json({
      token,
      needsOnboarding: !user.onboardingCompleted,
      user: {
        id: user.id,
        name: user.name,
        email: user.email,
        role: user.role,
        onboardingCompleted: user.onboardingCompleted,
        phone: user.phone,
        age: user.age,
        gender: user.gender,
        profilePhoto: user.profilePhoto
      }
    });
  } catch (e) {
    console.error(e);
    return res.status(401).json({ error: "Invalid Google token" });
  }
});

router.get("/me", requireAuth, async (req, res) => {
  const userId = req.user.sub;
  const user = await prisma.user.findUnique({ where: { id: userId } });
  if (!user) return res.status(404).json({ error: "User not found" });

  return res.json({
    id: user.id,
    name: user.name,
    email: user.email,
    role: user.role,
    onboardingCompleted: user.onboardingCompleted,
    phone: user.phone,
    age: user.age,
    gender: user.gender,
    profilePhoto: user.profilePhoto
  });
});

router.patch("/me", requireAuth, async (req, res) => {
  const schema = z.object({
    name: z.string().min(1).optional(),
    phone: z.string().optional().nullable(),
    age: z.coerce.number().int().positive().optional().nullable(),
    gender: z.string().optional().nullable(),
    profilePhoto: z.string().url().optional().nullable()
  });

  const parsed = schema.safeParse(req.body);
  if (!parsed.success) return res.status(400).json({ error: "Invalid payload" });

  const userId = req.user.sub;
  const updated = await prisma.user.update({
    where: { id: userId },
    data: {
      ...(parsed.data.name !== undefined ? { name: parsed.data.name } : {}),
      ...(parsed.data.phone !== undefined ? { phone: parsed.data.phone ?? null } : {}),
      ...(parsed.data.age !== undefined ? { age: parsed.data.age ?? null } : {}),
      ...(parsed.data.gender !== undefined ? { gender: parsed.data.gender ?? null } : {}),
      ...(parsed.data.profilePhoto !== undefined ? { profilePhoto: parsed.data.profilePhoto ?? null } : {})
    }
  });

  return res.json({
    id: updated.id,
    name: updated.name,
    email: updated.email,
    role: updated.role,
    onboardingCompleted: updated.onboardingCompleted,
    phone: updated.phone,
    age: updated.age,
    gender: updated.gender,
    profilePhoto: updated.profilePhoto
  });
});

router.post("/onboarding/complete", requireAuth, async (req, res) => {
  const schema = z.object({
    role: z.enum(["PATIENT", "DOCTOR"])
  });
  const parsed = schema.safeParse(req.body);
  if (!parsed.success) return res.status(400).json({ error: "Invalid payload" });

  const userId = req.user.sub;
  const updated = await prisma.user.update({
    where: { id: userId },
    data: {
      role: parsed.data.role,
      onboardingCompleted: true
    }
  });

  return res.json({
    success: true,
    user: {
      id: updated.id,
      name: updated.name,
      email: updated.email,
      role: updated.role,
      onboardingCompleted: updated.onboardingCompleted,
      phone: updated.phone,
      age: updated.age,
      gender: updated.gender,
      profilePhoto: updated.profilePhoto
    }
  });
});

