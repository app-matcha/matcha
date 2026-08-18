import { Stack } from 'expo-router'

export default function ModalLayout() {
  return (
    <Stack
      screenOptions={{
        presentation: 'formSheet',
        sheetGrabberVisible: true,
        sheetCornerRadius: 20,
        sheetAllowedDetents: [0.85, 1],
        headerShown: false,
      }}
    />
  )
}
