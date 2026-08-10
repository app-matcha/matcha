import type { ExpoConfig } from 'expo/config'

const config: ExpoConfig = {
  name: 'matcha',
  slug: 'matcha',
  version: '1.0.0',
  scheme: 'matcha',
  orientation: 'portrait',
  icon: './assets/icon.png',
  userInterfaceStyle: 'light',
  ios: {
    supportsTablet: true,
    bundleIdentifier: 'com.matcha.app',
    infoPlist: {
      NSLocationWhenInUseUsageDescription:
        'This app uses location to show nearby matches and enhance your dating experience.',
    },
  },
  android: {
    package: 'com.matcha.app',
    adaptiveIcon: {
      foregroundImage: './assets/adaptive-icon.png',
      backgroundColor: '#ffffff',
    },
    permissions: ['ACCESS_FINE_LOCATION', 'ACCESS_COARSE_LOCATION'],
    config: {
      googleMaps: {
        apiKey: process.env.GOOGLE_MAPS_ANDROID_API_KEY,
      },
    },
  },
  web: {
    favicon: './assets/favicon.png',
  },
  plugins: [
    [
      'expo-location',
      {
        locationAlwaysAndWhenInUsePermission:
          'Allow Matcha to use your location to show nearby matches.',
      },
    ],
    'expo-video',
    [
      'expo-splash-screen',
      {
        image: './assets/splash-icon.png',
        resizeMode: 'contain',
        backgroundColor: '#ffffff',
      },
    ],
  ],
  experiments: {
    typedRoutes: true,
  },
}

export default config
