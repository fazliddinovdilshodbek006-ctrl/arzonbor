-- Test-week monitoring: user fields, Mini App events, bot messages, broadcasts.
ALTER TABLE "User" ADD COLUMN "username" TEXT,
ADD COLUMN "platform" TEXT,
ADD COLUMN "startParam" TEXT,
ADD COLUMN "lastSeenAt" TIMESTAMP(3),
ADD COLUMN "sessions" INTEGER NOT NULL DEFAULT 0,
ADD COLUMN "botStartedAt" TIMESTAMP(3),
ADD COLUMN "botBlockedAt" TIMESTAMP(3),
ADD COLUMN "lastLat" DOUBLE PRECISION,
ADD COLUMN "lastLng" DOUBLE PRECISION,
ADD COLUMN "locationAt" TIMESTAMP(3),
ADD COLUMN "nearStoreIds" TEXT;

CREATE INDEX "User_lastSeenAt_idx" ON "User"("lastSeenAt");

CREATE TABLE "UserEvent" (
    "id" BIGSERIAL NOT NULL,
    "userId" TEXT NOT NULL,
    "type" VARCHAR(24) NOT NULL,
    "productId" TEXT,
    "storeId" TEXT,
    "text" VARCHAR(120),
    "num" INTEGER,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "UserEvent_pkey" PRIMARY KEY ("id")
);
CREATE INDEX "UserEvent_createdAt_idx" ON "UserEvent"("createdAt");
CREATE INDEX "UserEvent_userId_createdAt_idx" ON "UserEvent"("userId", "createdAt");
CREATE INDEX "UserEvent_type_createdAt_idx" ON "UserEvent"("type", "createdAt");
ALTER TABLE "UserEvent" ADD CONSTRAINT "UserEvent_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

CREATE TABLE "BotMessage" (
    "id" TEXT NOT NULL,
    "userId" TEXT,
    "direction" VARCHAR(3) NOT NULL,
    "kind" VARCHAR(16) NOT NULL,
    "text" TEXT NOT NULL,
    "ok" BOOLEAN NOT NULL DEFAULT true,
    "error" TEXT,
    "broadcastId" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "BotMessage_pkey" PRIMARY KEY ("id")
);
CREATE INDEX "BotMessage_createdAt_idx" ON "BotMessage"("createdAt");
CREATE INDEX "BotMessage_userId_createdAt_idx" ON "BotMessage"("userId", "createdAt");
CREATE INDEX "BotMessage_broadcastId_idx" ON "BotMessage"("broadcastId");
ALTER TABLE "BotMessage" ADD CONSTRAINT "BotMessage_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

CREATE TABLE "Broadcast" (
    "id" TEXT NOT NULL,
    "text" TEXT NOT NULL,
    "buttonText" TEXT,
    "audience" TEXT NOT NULL DEFAULT 'all',
    "total" INTEGER NOT NULL DEFAULT 0,
    "sent" INTEGER NOT NULL DEFAULT 0,
    "failed" INTEGER NOT NULL DEFAULT 0,
    "blocked" INTEGER NOT NULL DEFAULT 0,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "finishedAt" TIMESTAMP(3),
    CONSTRAINT "Broadcast_pkey" PRIMARY KEY ("id")
);
