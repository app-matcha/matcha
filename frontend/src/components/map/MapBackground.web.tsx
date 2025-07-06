import React from 'react'
import { StyleSheet, View } from 'react-native'

interface Props {
  children: React.ReactNode
}

export default function MapBackground({ children }: Props) {
  return (
    <View style={styles.container}>
      <View style={styles.mapPlaceholder} />
      <View style={styles.overlay}>
        {children}
      </View>
    </View>
  )
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    position: 'relative',
  },
  mapPlaceholder: {
    position: 'absolute',
    top: 0,
    left: 0,
    right: 0,
    bottom: 0,
    backgroundColor: '#e8f5e8',
    // Add a subtle pattern or gradient to mimic a map
  },
  overlay: {
    flex: 1,
    backgroundColor: 'transparent',
  },
})
