-- Support bot AI: who wrote the answer, the AI's topic label, and whether it went on to the team.
ALTER TABLE "SupportMessage" ADD COLUMN "byAi" BOOLEAN NOT NULL DEFAULT false,
ADD COLUMN "topic" VARCHAR(16),
ADD COLUMN "escalated" BOOLEAN NOT NULL DEFAULT false;
