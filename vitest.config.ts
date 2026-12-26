/// <reference types="vitest" />
import { coverageConfigDefaults, defineConfig } from 'vitest/config';

// eslint-disable-next-line import-x/no-default-export
export default defineConfig({
  test: {
    clearMocks: true,
    coverage: {
      exclude: [...coverageConfigDefaults.exclude, '.lintstagedrc.cjs', '.prettierrc.cjs', 'src/index.ts', 'src/types.ts'],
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
