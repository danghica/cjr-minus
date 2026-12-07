import { defineRailway, project, service, volume } from "railway/iac";

export default defineRailway(() => {
  const saltplayerVolume = volume("saltplayer-volume", { alerts: { usage: { "100": {}, "80": {}, "95": {} } }, allowOnlineResize: true, region: "europe-west4-drams3a", sizeMB: 5000 });
  const saltplayer = service("saltplayer", {
    build: { buildEnvironment: "V3", builder: "DOCKERFILE", dockerfilePath: "Dockerfile" },
    healthcheck: "/health",
    healthcheckTimeout: 300,
    deploy: { restartPolicyType: "ON_FAILURE", restartPolicyMaxRetries: 5 },
    replicas: { "europe-west4-drams3a": 1 },
    volumeMounts: { "/data": saltplayerVolume },
  });

  return project("saltplayer-private", {
    variables: { managed: false },
    resources: [saltplayer, saltplayerVolume],
  });
});
