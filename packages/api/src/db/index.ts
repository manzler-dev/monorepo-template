import * as Sentry from "@sentry/node";
import { drizzle } from "drizzle-orm/node-postgres";
import { relations } from "./relations";
import { env } from "../env";

const db = drizzle(env.DATABASE_URL, { relations });
// Node stops the process on an "error" event that has no listener. The pool
// removes the failed idle connection.
db.$client.on("error", (err: Error) => {
  console.error("db pool error:", err);
  Sentry.captureException(err);
});

export default db;
