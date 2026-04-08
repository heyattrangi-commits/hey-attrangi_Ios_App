import { PrismaClient } from "@prisma/client";

const prisma = new PrismaClient();

async function main() {
  const now = new Date();
  const tomorrow = new Date(now.getTime() + 24 * 60 * 60 * 1000);
  const dayAfter = new Date(now.getTime() + 2 * 24 * 60 * 60 * 1000);

  const existing = await prisma.therapist.count();
  if (existing > 0) return;

  await prisma.therapist.createMany({
    data: [
      {
        name: "Dr. Priya Sharma",
        profileImage: "person.circle.fill",
        specialization: "Anxiety & Stress",
        experienceYears: 10,
        languages: ["English", "Hindi"],
        sessionPrice: 1500,
        bio: "Dr. Priya specializes in helping clients navigate severe stress and anxiety through structured cognitive behavioral therapy approaches.",
        nextAvailableAt: tomorrow
      },
      {
        name: "Dr. Rajesh Kumar",
        profileImage: "person.circle.fill",
        specialization: "Depression & Trauma",
        experienceYears: 12,
        languages: ["English", "Telugu", "Tamil"],
        sessionPrice: 1800,
        bio: "Dr. Rajesh creates a safe space for individuals dealing with past traumas and clinical depression, utilizing EMDR alongside talk therapy.",
        nextAvailableAt: tomorrow
      },
      {
        name: "Dr. Ayesha Khan",
        profileImage: "person.circle.fill",
        specialization: "Relationships",
        experienceYears: 8,
        languages: ["English", "Urdu"],
        sessionPrice: 1200,
        bio: "Dr. Ayesha works primarily with couples and individuals seeking to resolve interpersonal conflicts and build stronger relationships.",
        nextAvailableAt: dayAfter
      }
    ]
  });
}

main()
  .then(async () => {
    await prisma.$disconnect();
  })
  .catch(async (e) => {
    console.error(e);
    await prisma.$disconnect();
    process.exit(1);
  });

