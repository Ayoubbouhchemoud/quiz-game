import { CapacitorConfig } from '@capacitor/cli'

const config: CapacitorConfig = {
  appId: 'com.quizgame.app',
  appName: 'Quiz Game',
  webDir: 'out',
  server: {
    androidScheme: 'https',
  },
}

export default config
