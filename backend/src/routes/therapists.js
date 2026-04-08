import express from "express";
import { prisma } from "../db.js";

export const router = express.Router();

function normalizeImageUrl(raw) {
  if (!raw) return "person.circle.fill";
  if (raw.startsWith("http://") || raw.startsWith("https://")) return raw;
  if (raw.startsWith("/")) {
    const base = process.env.APP_WEB_BASE_URL?.trim() || "http://localhost:3000";
    return `${base.replace(/\/$/, "")}${raw}`;
  }
  return raw;
}

router.get("/", async (_req, res) => {
  const doctors = await prisma.doctor.findMany({
    where: { status: "APPROVED" },
    orderBy: { updatedAt: "desc" },
    take: 200
  });

  const now = new Date();
  const normalizedDoctors = doctors.map((d) => ({
    id: d.id,
    name: d.fullName ?? "Doctor",
    profileImage: normalizeImageUrl(d.profilePhoto),
    specialization: d.primarySpecialization ?? d.specialization ?? "Therapy",
    experienceYears: d.yearsOfExperience ?? 0,
    languages: d.languagesSpoken ?? [],
    sessionPrice: d.consultationFee ?? 0,
    bio: d.bio ?? "Experienced therapist.",
    nextAvailableSlot: now
  }));

  return res.json(normalizedDoctors);
});

router.get("/:id", async (req, res) => {
  const id = req.params.id;
  const therapist = await prisma.therapist.findUnique({ where: { id } });
  if (therapist) {
    return res.json({
      id: therapist.id,
      name: therapist.name,
      profileImage: therapist.profileImage,
      specialization: therapist.specialization,
      experienceYears: therapist.experienceYears,
      languages: therapist.languages,
      sessionPrice: therapist.sessionPrice,
      bio: therapist.bio,
      nextAvailableSlot: therapist.nextAvailableAt
    });
  }

  const doctor = await prisma.doctor.findUnique({ where: { id } });
  if (doctor) {
    return res.json({
      id: doctor.id,
      name: doctor.fullName ?? "Doctor",
      profileImage: normalizeImageUrl(doctor.profilePhoto),
      specialization: doctor.primarySpecialization ?? doctor.specialization ?? "Therapy",
      experienceYears: doctor.yearsOfExperience ?? 0,
      languages: doctor.languagesSpoken ?? [],
      sessionPrice: doctor.consultationFee ?? 0,
      bio: doctor.bio ?? "Experienced therapist.",
      nextAvailableSlot: new Date()
    });
  }

  return res.status(404).json({ error: "Not found" });
});

