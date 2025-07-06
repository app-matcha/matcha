import { useState, useEffect } from 'react'
import { View, StyleSheet, Text, Dimensions } from 'react-native'
import { Redirect } from 'expo-router'
import { supabase } from '../src/api/client'
import { Session } from '@supabase/supabase-js'
import MapView, { Marker } from 'react-native-maps'
import BottomNavigation from '../src/components/BottomNavigation'

const { width: screenWidth, height: screenHeight } = Dimensions.get('window')

// Mock restaurant locations for the map
const mockRestaurantLocations = [
  {
    id: '1',
    name: 'Lupita Pizzaria',
    cuisine: 'Italian',
    rating: 4.8,
    coordinate: {
      latitude: 37.7849,
      longitude: -122.4094,
    },
  },
  {
    id: '2',
    name: 'Sakura Sushi',
    cuisine: 'Japanese',
    rating: 4.6,
    coordinate: {
      latitude: 37.7849,
      longitude: -122.4114,
    },
  },
  {
    id: '3',
    name: 'Taco Libre',
    cuisine: 'Mexican',
    rating: 4.7,
    coordinate: {
      latitude: 37.7869,
      longitude: -122.4094,
    },
  },
  {
    id: '4',
    name: 'Café Paris',
    cuisine: 'French',
    rating: 4.9,
    coordinate: {
      latitude: 37.7869,
      longitude: -122.4114,
    },
  },
  {
    id: '5',
    name: 'Spice Palace',
    cuisine: 'Indian',
    rating: 4.6,
    coordinate: {
      latitude: 37.7829,
      longitude: -122.4094,
    },
  },
]

export default function MapPage() {
  const [session, setSession] = useState<Session | null>(null)
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    supabase.auth.getSession().then(({ data: { session } }) => {
      setSession(session)
      setLoading(false)
    })

    const { data: { subscription } } = supabase.auth.onAuthStateChange((_event, session) => {
      setSession(session)
    })

    return () => subscription.unsubscribe()
  }, [])

  if (loading) {
    return (
      <View style={[styles.container, { justifyContent: 'center', alignItems: 'center' }]}>
        <Text>Loading...</Text>
      </View>
    )
  }

  if (!session) {
    return <Redirect href="/auth" />
  }

  return (
    <View style={styles.container}>
      {/* Map - Full Background */}
      <MapView
        style={styles.map}
        initialRegion={{
          latitude: 37.7849,
          longitude: -122.4094,
          latitudeDelta: 0.0122,
          longitudeDelta: 0.0121,
        }}
      >
        {mockRestaurantLocations.map((restaurant) => (
          <Marker
            key={restaurant.id}
            coordinate={restaurant.coordinate}
            title={restaurant.name}
            description={`${restaurant.cuisine} • ⭐ ${restaurant.rating}`}
          />
        ))}
      </MapView>

      {/* Bottom Navigation - Floating over map */}
      <View style={styles.navigationContainer}>
        <BottomNavigation backgroundColor="rgba(255, 255, 255, 0.95)" />
      </View>
    </View>
  )
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
  },
  map: {
    ...StyleSheet.absoluteFillObject,
  },
  navigationContainer: {
    position: 'absolute',
    bottom: 0,
    left: 0,
    right: 0,
    paddingBottom: 20,
  },
})
