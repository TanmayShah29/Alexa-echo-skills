export type Health = {
  status: "ok";
  service: "alexa-web";
  deployment: string;
  time: string;
};

export function getHealth(env: Record<string, string | undefined> = process.env, now: Date = new Date()): Health {
  return {
    status: "ok",
    service: "alexa-web",
    deployment: env.VERCEL_DEPLOYMENT_ID ?? env.VERCEL_GIT_COMMIT_SHA ?? "local",
    time: now.toISOString(),
  };
}
