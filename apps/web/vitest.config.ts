import { defineConfig } from "vitest/config";

// Keep the app plugins out of the tests: they start a server environment that
// cannot load React.
export default defineConfig({
  resolve: { tsconfigPaths: true },
});
