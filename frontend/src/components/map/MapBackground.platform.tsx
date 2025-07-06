import React from 'react'
import { Platform } from 'react-native'

// Platform-specific imports
import MapBackgroundNative from './MapBackground.native'
import MapBackgroundWeb from './MapBackground.web'

const MapBackground = Platform.select({
  default: MapBackgroundNative,
  web: MapBackgroundWeb,
})

interface Props {
  children: React.ReactNode
}

export default function MapBackgroundWrapper({ children }: Props) {
  if (!MapBackground) {
    throw new Error('MapBackground component not available for this platform')
  }
  
  return <MapBackground>{children}</MapBackground>
}
