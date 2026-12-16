import { z } from "zod";
import "./load-env";

export const envSchema = z.object({
  BETTER_AUTH_SECRET: z.string(),
  BETTER_AUTH_URL: z.string(),

  DATABASE_URL: z.string(),
  PORT: z.coerce.number(),
  CLIENT_ORIGIN: z.string(),
  // Leave unset to send no events, e.g. in local development.
  SENTRY_DSN: z.string().optional(),

  BUCKET_REGION: z.string(),
  BUCKET_ACCESS_KEY_ID: z.string(),
  BUCKET_SECRET_KEY: z.string(),
  BUCKET_NAME: z.string(),
  BUCKET_URL: z.string(),
  BUCKET_ENDPOINT: z.string().optional(),

  SMTP_HOST: z.string().default("localhost"),
  SMTP_PORT: z.coerce.number(),
  SMTP_SECURE: z.coerce.boolean().default(false),
  SMTP_USER: z.string().optional(),
  SMTP_PASSWORD: z.string().optional(),
  SMTP_FROM: z.string().default("Template <noreply@template.local>"),

  EXPO_ACCESS_TOKEN: z.string().optional(),

  REVIEW_EMAIL: z.email().toLowerCase().optional(),
  REVIEW_OTP: z
    .string()
    .regex(/^\d{6}$/)
    .optional(),
});

export type Env = z.infer<typeof envSchema>;

export const env = envSchema.parse(process.env);
