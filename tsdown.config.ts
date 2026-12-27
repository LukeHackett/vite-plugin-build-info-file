import { defineConfig } from 'tsdown';

export default defineConfig({
  clean: true,
  deps: {
    neverBundle: true,
  },
  dts: {
    cjsDefault: false,
  },
  entry: ['src/index.ts'],
  // Keep .js/.d.ts for ESM (rather than .mjs/.d.mts) to match the package.json exports map
  fixedExtension: false,
  format: ['cjs', 'esm'],
  // Keep the exports.default shape that consumers of the tsup build relied on
  outputOptions: {
    exports: 'named',
  },
  target: false,
});
