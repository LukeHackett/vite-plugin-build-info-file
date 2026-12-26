/// <reference types="vitest" />
import { coverageConfigDefaults, defineConfig } from 'vitest/config';

export default defineConfig({
  test: {
    clearMocks: true,
    coverage: {
      exclude: [...coverageConfigDefaults.exclude, 'src/index.ts', 'src/types.ts'],
      provider: 'v8',
      // The coverage summary is attached to the pull request comments by the build workflow.
      reporter: [...coverageConfigDefaults.reporter, 'json-summary'],
      reportOnFailure: true,
      thresholds: {
        100: true,
      },
    },
    mockReset: true,
  },
});
