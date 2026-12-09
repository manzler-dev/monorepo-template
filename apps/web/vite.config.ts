import { defineConfig } from "vite";
import { devtools } from "@tanstack/devtools-vite";
import { tanstackStart } from "@tanstack/react-start/plugin/vite";
import { nitro } from "nitro/vite";
import viteReact from "@vitejs/plugin-react";
import tailwindcss from "@tailwindcss/vite";
import { existsSync, readFileSync } from "node:fs";
import { parseEnv } from "node:util";

// Read the file without putting it in process.env: it also holds the API's
// PORT.
const portsFile = new URL("../../.env.ports", import.meta.url);
const ports = existsSync(portsFile)
  ? parseEnv(readFileSync(portsFile, "utf8"))
  : {};
const webPort = process.env.WEB_PORT ?? ports.WEB_PORT;

const config = defineConfig({
  resolve: { tsconfigPaths: true },
  server: webPort ? { port: Number(webPort), strictPort: true } : undefined,
  plugins: [devtools(), tailwindcss(), tanstackStart(), nitro(), viteReact()],
});

export default config;
