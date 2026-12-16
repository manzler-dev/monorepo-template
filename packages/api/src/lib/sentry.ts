import * as Sentry from "@sentry/node";
import { env } from "../env";

Sentry.init({
  dsn: env.SENTRY_DSN,
  enabled: !!env.SENTRY_DSN,
  // The SDK sends all of these by default. Requests carry session cookies and
  // user locations, so send none.
  dataCollection: {
    userInfo: false,
    cookies: false,
    httpHeaders: false,
    httpBodies: [],
    urlQueryParams: false,
    databaseQueryData: false,
    stackFrameVariables: false,
  },
});
