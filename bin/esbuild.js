#!/usr/bin/env node

const esbuild = require('esbuild');
const vuePlugin = require('esbuild-plugin-vue-next');

const watch = process.argv.includes('--watch');

const config = {
  entryPoints: ['app/javascript/application.js'], 
  bundle: true,
  sourcemap: true,
  format: 'esm',
  outdir: 'app/assets/builds',
  publicPath: '/assets',
  define: {
    '__VUE_OPTIONS_API__': 'true',
    '__VUE_PROD_DEVTOOLS__': 'false',
    '__VUE_PROD_HYDRATION_MISMATCH_DETAILS__': 'false'
  },
  plugins: [vuePlugin()],
};

if (watch) {
  esbuild
    .context(config)
    .then(context => {
      console.log('[watch] build finished, watching for changes...');
      return context.watch();
    })
    .catch(() => process.exit(1));
} else {
  esbuild.build(config).catch(() => process.exit(1));
}
