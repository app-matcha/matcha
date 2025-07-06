import 'react-native-url-polyfill/auto'
import { Stack } from 'expo-router'
import { StatusBar } from 'expo-status-bar'

export default function RootLayout() {
  return (
    <>
      <Stack
        screenOptions={{
          headerShown: false,
        }}
      >
        <Stack.Screen name="index" />
        <Stack.Screen name="auth" />
        <Stack.Screen name="account" />
        <Stack.Screen name="map" />
        <Stack.Screen 
          name="(modal)" 
          options={{ 
            presentation: 'transparentModal',
            headerShown: false 
          }} 
        />
      </Stack>
      <StatusBar style="auto" />
    </>
  )
}
