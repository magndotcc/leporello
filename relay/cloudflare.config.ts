import { bindings, defineConfig, triggers } from "cf/config";

export default defineConfig({
	worker: {
		name: "leporello-relay",
		compatibilityDate: "2026-10-01",
		entrypoint: "worker.js",
		triggers: [
			triggers.scheduled({
				schedule: "17 3 * * *",
			}),
		],
		env: {
			FILES: bindings.r2({
				name: "leporello-relay",
			}),
		},
	},
});
