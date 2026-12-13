import "dotenv/config";
import express from "express";
import type { Request, Response } from "express";
import path from "path";
import crypto from "crypto";
import { fileURLToPath } from "url";
import { createServer as createViteServer } from "vite";
import { GoogleGenAI, ImageTask, ThinkingLevel } from "@google/genai";

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const PORT = Number(process.env.PORT || 3000);
const isProduction = process.env.NODE_ENV === "production";

interface OtpSession {
  code: string;
  phone: string;
  email: string;
  mode: "phone_email" | "phone_only";
  expiresAt: number;
  attempts: number;
}

const otpStore = new Map<string, OtpSession>();

function getBetaImageClient() {
  const apiKey = process.env.GEMINI_API_KEY;
  if (!apiKey || apiKey === "MY_GEMINI_API_KEY") {
    return null;
  }
  return new GoogleGenAI({
    apiKey,
    httpOptions: {
      apiVersion: "v1beta",
      timeout: 300_000,
      headers: {
        "User-Agent": "aistudio-build",
      },
    },
  });
}

function maskPhone(phone: string): string {
  const cleaned = phone.trim();
  if (cleaned.length <= 4) return cleaned;
  const last4 = cleaned.slice(-4);
  const prefix = cleaned.slice(0, Math.min(4, cleaned.length - 4));
  return `${prefix} •••-${last4}`;
}

function maskEmail(email: string): string {
  const trimmed = email.trim();
  const atIndex = trimmed.indexOf("@");
  if (atIndex <= 1) return trimmed;
  const name = trimmed.slice(0, atIndex);
  const domain = trimmed.slice(atIndex);
  return `${name[0]}•••${name.slice(-1)}${domain}`;
}

async function startServer() {
  const app = express();
  app.use(express.json({ limit: "2mb" }));

  // Passwordless OTP request endpoint
  app.post("/api/auth/send-code", (req: Request, res: Response) => {
    const body = req.body as {
      phone?: string;
      email?: string;
      mode?: "phone_email" | "phone_only";
    };

    const phone = (body.phone || "").trim();
    const email = (body.email || "").trim();
    const mode = body.mode === "phone_only" ? "phone_only" : "phone_email";

    const digitsOnly = phone.replace(/\D/g, "");
    if (digitsOnly.length < 7 || digitsOnly.length > 15) {
      res.status(400).json({ error: "Enter a valid mobile number (7 to 15 digits)." });
      return;
    }

    if (mode === "phone_email") {
      const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
      if (!emailRegex.test(email)) {
        res.status(400).json({ error: "Enter a valid email address." });
        return;
      }
    }

    const sessionId = crypto.randomUUID();
    const code = String(crypto.randomInt(100000, 999999));

    otpStore.set(sessionId, {
      code,
      phone,
      email: mode === "phone_email" ? email : "",
      mode,
      expiresAt: Date.now() + 5 * 60 * 1000,
      attempts: 0,
    });

    // Clean up expired sessions opportunistically
    const now = Date.now();
    for (const [key, value] of otpStore.entries()) {
      if (value.expiresAt < now) {
        otpStore.delete(key);
      }
    }

    res.json({
      sessionId,
      maskedPhone: maskPhone(phone),
      maskedEmail: mode === "phone_email" ? maskEmail(email) : null,
      expiresInSeconds: 300,
      // Provided strictly as a preview convenience for testing the OTP flow without an SMS gateway
      previewCode: code,
    });
  });

  // Passwordless OTP verification endpoint
  app.post("/api/auth/verify-code", (req: Request, res: Response) => {
    const body = req.body as { sessionId?: string; code?: string };
    const sessionId = (body.sessionId || "").trim();
    const code = (body.code || "").trim();

    if (!sessionId || !/^\d{6}$/.test(code)) {
      res.status(400).json({ error: "Enter the 6-digit verification code." });
      return;
    }

    const session = otpStore.get(sessionId);
    if (!session) {
      res.status(404).json({ error: "Verification session expired. Request a new code." });
      return;
    }

    if (Date.now() > session.expiresAt) {
      otpStore.delete(sessionId);
      res.status(410).json({ error: "Verification code expired. Please request a fresh code." });
      return;
    }

    session.attempts += 1;
    if (session.attempts > 5) {
      otpStore.delete(sessionId);
      res.status(429).json({ error: "Too many incorrect attempts. Request a new code." });
      return;
    }

    if (session.code !== code) {
      res.status(401).json({ error: "That code does not match. Check the digits and try again." });
      return;
    }

    otpStore.delete(sessionId);

    res.json({
      verified: true,
      user: {
        id: crypto.createHash("sha256").update(session.phone).digest("hex").slice(0, 12),
        phone: session.phone,
        email: session.email || null,
        mode: session.mode,
        verifiedAt: new Date().toISOString(),
      },
    });
  });

  // Nano Banana 3 Layered SVG Generation (v1beta)
  app.post("/api/svg/generate", async (req: Request, res: Response) => {
    try {
      const imageBetaAi = getBetaImageClient();
      if (!imageBetaAi) {
        res.status(400).json({
          error:
            "A paid GEMINI_API_KEY is not configured in Settings > Secrets. Add a paid API key to generate custom layered SVGs with Nano Banana 3, or customize the built-in clinical illustration templates.",
        });
        return;
      }

      const body = req.body as { prompt?: string; aspectRatio?: string };
      const prompt = (body.prompt || "").trim();
      const aspectRatio = (body.aspectRatio || "4:3").trim();

      if (!prompt || prompt.length > 600) {
        res.status(400).json({ error: "Provide a concise illustration prompt (1 to 600 characters)." });
        return;
      }

      const response = await imageBetaAi.models.generateContent({
        model: "gemini-nano-banana-3",
        contents: {
          parts: [
            {
              text: `Clean, minimalist clinical health app vector illustration with well-organized named SVG <g> layers and editable <text> labels. Deep evergreen teal (#0B4F44), soft mint (#E6F2EE), warm coral (#E85D3F), crisp white surfaces. ${prompt}`,
            },
          ],
        },
        config: {
          thinkingConfig: {
            thinkingLevel: ThinkingLevel.MEDIUM,
          },
          imageConfig: {
            task: ImageTask.SVG_LAYERING,
            aspectRatio,
          },
        },
      });

      let svgMarkup = "";
      let previewDataUrl = "";

      for (const part of response.candidates?.[0]?.content?.parts ?? []) {
        if (part.thought) continue;
        if (part.inlineData?.data) {
          const mime = part.inlineData.mimeType ?? "";
          if (mime.includes("svg")) {
            svgMarkup = Buffer.from(part.inlineData.data, "base64").toString("utf-8");
          } else if (mime.startsWith("image/")) {
            previewDataUrl = `data:${mime};base64,${part.inlineData.data}`;
          }
        }
      }

      if (!svgMarkup) {
        res.status(502).json({
          error: "Nano Banana 3 did not return an image/svg+xml layer payload for this prompt.",
        });
        return;
      }

      res.json({
        svgMarkup,
        previewDataUrl: previewDataUrl || null,
      });
    } catch (error) {
      const message =
        error instanceof Error ? error.message : "Failed to generate layered SVG.";
      res.status(500).json({ error: message });
    }
  });

  // Care Assistant endpoint using gemini-4-hydrogen
  app.post("/api/assistant/chat", async (req: Request, res: Response) => {
    try {
      const apiKey = process.env.GEMINI_API_KEY;
      if (!apiKey || apiKey === "MY_GEMINI_API_KEY") {
        res.status(400).json({
          error:
            "GEMINI_API_KEY is not configured in Settings > Secrets. Add an API key to ask live questions in the Care Assistant.",
        });
        return;
      }

      const body = req.body as { message?: string; contextSummary?: string };
      const message = (body.message || "").trim();
      if (!message || message.length > 1000) {
        res.status(400).json({ error: "Enter a question between 1 and 1000 characters." });
        return;
      }

      const ai = new GoogleGenAI({
        apiKey,
        httpOptions: {
          headers: {
            "User-Agent": "aistudio-build",
          },
        },
      });

      const response = await ai.models.generateContent({
        model: "gemini-4-hydrogen",
        contents: body.contextSummary
          ? `Patient non-sensitive context: ${body.contextSummary}\n\nQuestion: ${message}`
          : message,
        config: {
          systemInstruction:
            "You are the Health Buxus Care Assistant. Explain medical terms, help patients prepare questions for doctor visits, and share general preventive wellness guidance clearly and concisely. Never diagnose conditions or alter prescribed medications; remind users to consult a clinician for medical decisions or urgent symptoms.",
          thinkingConfig: {
            thinkingLevel: ThinkingLevel.LOW,
          },
        },
      });

      const reply = (response.text ?? "").trim();
      if (!reply) {
        res.status(502).json({ error: "Care Assistant returned an empty response." });
        return;
      }

      res.json({ reply });
    } catch (error) {
      const message =
        error instanceof Error ? error.message : "Care Assistant request failed.";
      res.status(500).json({ error: message });
    }
  });

  if (!isProduction) {
    const vite = await createViteServer({
      server: { middlewareMode: true },
      appType: "spa",
    });
    app.use(vite.middlewares);
  } else {
    const distPath = path.resolve(__dirname, "dist");
    app.use(express.static(distPath));
    app.get("/{*path}", (_req: Request, res: Response) => {
      res.sendFile(path.join(distPath, "index.html"));
    });
  }

  app.listen(PORT, "0.0.0.0", () => {
    console.log(`Health Buxus server running on http://0.0.0.0:${PORT}`);
  });
}

startServer().catch((err) => {
  console.error("Failed to start server:", err);
  process.exit(1);
});
