import React from 'react'
import { View, TouchableOpacity, Text, StyleSheet } from 'react-native'
import { router, usePathname } from 'expo-router'

interface BottomNavigationProps {
  backgroundColor?: string
}

export default function BottomNavigation({ backgroundColor = 'rgba(255, 255, 255, 0.1)' }: BottomNavigationProps) {
  const pathname = usePathname()

  const isActive = (route: string) => {
    if (route === '/' && pathname === '/') return true
    if (route !== '/' && pathname.includes(route)) return true
    return false
  }

  return (
    <View style={[styles.bottomNav, { backgroundColor }]}>
      <TouchableOpacity 
        style={[styles.navButton, isActive('/map') && styles.activeNavButton]}
        accessibilityLabel="Map"
        onPress={() => {
          if (!isActive('/map')) {
            router.push('/map')
          }
        }}
      >
        <Text style={styles.navIcon}>📍</Text>
      </TouchableOpacity>
      <TouchableOpacity 
        style={[styles.navButton, isActive('/') && styles.activeNavButton]}
        accessibilityLabel="Home"
        onPress={() => {
          if (!isActive('/')) {
            router.push('/')
          }
        }}
      >
        <Text style={styles.navIcon}>🏠</Text>
      </TouchableOpacity>
      <TouchableOpacity 
        style={[styles.navButton, isActive('/account') && styles.activeNavButton]}
        accessibilityLabel="Account"
        onPress={() => {
          if (!isActive('/account')) {
            router.push('/account')
          }
        }}
      >
        <Text style={styles.navIcon}>👤</Text>
      </TouchableOpacity>
    </View>
  )
}

const styles = StyleSheet.create({
  bottomNav: {
    flexDirection: 'row',
    justifyContent: 'space-around',
    alignItems: 'center',
    paddingHorizontal: 40,
    paddingVertical: 20,
    borderRadius: 25,
    marginHorizontal: 20,
  },
  navButton: {
    width: 50,
    height: 50,
    borderRadius: 12,
    backgroundColor: 'rgba(255, 255, 255, 0.2)',
    justifyContent: 'center',
    alignItems: 'center',
  },
  activeNavButton: {
    backgroundColor: 'rgba(255, 255, 255, 0.4)',
  },
  navIcon: {
    fontSize: 24,
    textAlign: 'center',
    color: '#000',
    fontWeight: '600',
  },
})
