import type { CapacitorConfig } from '@capacitor/cli';

const config: CapacitorConfig = {
  appId: 'io.ionic.starter',
  appName: 'mobile-v4',
  webDir: 'dist',
  android: {
    path: 'android',
  },
  ios: {
    path: 'apple',
  },
};

export default config;
