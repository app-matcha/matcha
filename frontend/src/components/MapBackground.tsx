import React from 'react'
import { Platform } from 'react-native'

// Platform-specific imports
const MapBackgroundNative = Platform.select({
  default: () => require('./MapBackground.native').default,
  web: () => require('./MapBackground.web').default,
})()

interface Props {
  children: React.ReactNode
}

export default function MapBackground({ children }: Props) {
  return <MapBackgroundNative>{children}</MapBackgroundNative>
}
