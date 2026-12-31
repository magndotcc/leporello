import { bindings, defineConfig, triggers } from "cf/config";

// The service behind the released app takes uploads without a password, within the limits in worker.js.
// Your own copy asks for the password unless you deploy it with LEPORELLO_SHARED=yes too.
const shared = process.env.LEPORELLO_SHARED === "yes";

export default defineConfig({
	worker: {
		name: "leporello-relay",
		compatibilityDate: "2026-10-01",
		entrypoint: "worker.js",
		domains: shared ? ["leporello.eickhoff.rocks"] : [],
		workersDev: !shared,
		triggers: [
			triggers.scheduled({
				schedule: "17 3 * * *",
			}),
		],
		env: {
			FILES: bindings.r2({
				name: "leporello-relay",
			}),
			OPEN: bindings.text(shared ? "yes" : "no"),
			PER_MINUTE: bindings.rateLimit({
				namespace: "7201",
				simple: { limit: 3, period: 60 },
			}),
		},
	},
});
