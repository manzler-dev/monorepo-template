import { config } from "dotenv";

// The first file that sets a value wins. ports.sh writes .env.ports.
config({ path: ["../../.env.ports", ".env"] });
