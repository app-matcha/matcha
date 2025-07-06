import { Stack } from 'expo-router'

export default function ModalLayout() {
  return (
    <Stack
      screenOptions={{
        presentation: 'transparentModal',
        headerShown: false,
        gestureEnabled: true,
        gestureDirection: 'vertical',
        animationTypeForReplace: 'push',
        contentStyle: { backgroundColor: 'transparent' },
      }}
    >
      <Stack.Screen 
        name="restaurant/[id]" 
        options={{
          presentation: 'transparentModal',
          headerShown: false,
          gestureEnabled: true,
          gestureDirection: 'vertical',
          contentStyle: { backgroundColor: 'transparent' },
        }} 
      />
    </Stack>
  )
}
