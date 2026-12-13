import { sql } from "drizzle-orm";
import { type FastifyPluginCallback } from "fastify";
import db from "../../db/index";

/** Answers 200 only when the database answers. Fly and the uptime monitor call it. */
export const healthRoutes: FastifyPluginCallback = async (fastify) => {
  fastify.get("/health", async () => {
    await db.execute(sql`select 1`);
    return { ok: true };
  });
};
