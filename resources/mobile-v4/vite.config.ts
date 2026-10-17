/// <reference types="vitest" />

import legacy from '@vitejs/plugin-legacy'
import vue from '@vitejs/plugin-vue'
import path from 'path'
import { defineConfig, loadEnv } from 'vite'
import fs from 'fs';



export default defineConfig(({ command ,mode } : ConfigEnv) => {
  const isBuild = command === 'build';
  const isDev   = command === 'serve';

  console.log('Vite command:', command, 'mode:', mode);

  let modeEnv = isBuild ? 'production' : 'dev';
  const env = loadEnv(modeEnv, process.cwd(), '')
  //console.log('command', command);
  //console.log('env', env);
  let https = null;
  if (env.APP_CERT_PATH) {
      https =  {
          key: fs.readFileSync(path.resolve(__dirname, env.APP_CERT_PATH + '/key.pem')),
          cert: fs.readFileSync(path.resolve(__dirname, env.APP_CERT_PATH + '/cert.pem')),
      }
  };
  return {
    plugins: [
      vue(),
      legacy({
        renderLegacyChunks: false,
      })
    ],
    resolve: {
      alias: {
        '@': path.resolve(__dirname, './src'),
        '@cupparis-lib' : path.resolve(__dirname, './cupparis-primevue/src'),
        '@templates' : path.resolve(__dirname, './cupparis-primevue/src/templates-mobile'),
      },
    },
    server: {
      host: '0.0.0.0',
      hot: true,
      port: env.APP_PORT,
      allowedHosts : [env.APP_DOMAIN],
      https : https,
      watch: {
          usePolling: true,
          //ignored: ['@external/ModelConfs',env.APP_RESOURCES_PATH + '/ModelConfs']
      },
      fs: {
          allow: [
              '.', // Permetti la directory del progetto
              //path.resolve(__dirname, env.APP_RESOURCES_PATH),
              //path.resolve(__dirname,'/home/vagrant/workspace/newgit/cupparis10/resources/roma-vue-4.0.0'),

          ]
      },
      proxy: {
          '/api': {
              target: env.APP_TARGET,
              changeOrigin: true,
              secure: false,
              ws: true,
              rewrite: (path) => {
                  path = path.replace(/^\/api/, 'api');
                  console.log('proxy path',env.APP_TARGET, path);
                  return path;
              },
          },
      },
  },
    test: {
      globals: true,
      environment: 'jsdom'
    }
  }
})

