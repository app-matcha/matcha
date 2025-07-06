import React, { useState, useEffect } from 'react'
import { View, StyleSheet, Text, Platform } from 'react-native'
import MapView, { Marker, PROVIDER_GOOGLE, PROVIDER_DEFAULT } from 'react-native-maps'
import * as Location from 'expo-location'
import BottomNavigation from '../BottomNavigation'

interface LocationCoords {
  latitude: number
  longitude: number
}

interface Restaurant {
  id: string
  name: string
  cuisine: string
  rating: number
  coordinate: {
    latitude: number
    longitude: number
  }
}

// Mock restaurant locations for the map
const mockRestaurantLocations: Restaurant[] = [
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

export default function MapScreen() {
  const [location, setLocation] = useState<LocationCoords | null>(null)
  const [errorMsg, setErrorMsg] = useState<string | null>(null)

  useEffect(() => { 
    getCurrentLocation()
  }, [])

  const getCurrentLocation = async () => {
    try {
      let { status } = await Location.requestForegroundPermissionsAsync()
      if (status !== 'granted') {
        setErrorMsg('Permission to access location was denied')
        // Default to a nice location (San Francisco) if permission denied
        setLocation({
          latitude: 37.7849,
          longitude: -122.4094,
        })
        return
      }

      let currentLocation = await Location.getCurrentPositionAsync({
        accuracy: Location.Accuracy.High,
        timeInterval: 1000,
        distanceInterval: 1,
      })
      setLocation({
        latitude: currentLocation.coords.latitude,
        longitude: currentLocation.coords.longitude,
      })
    } catch (error) {
      setErrorMsg('Error getting location')
      // Default location fallback
      setLocation({
        latitude: 37.7849,
        longitude: -122.4094,
      })
    }
  }

  if (!location) {
    return (
      <View style={[styles.container, styles.centered]}>
        <Text style={styles.loadingText}>
          {errorMsg || 'Getting your location...'}
        </Text>
      </View>
    )
  }

  return (
    <View style={styles.container}>
      {/* Map - Full Background */}
      <MapView
        style={styles.map}
        provider={Platform.OS === 'android' ? PROVIDER_GOOGLE : PROVIDER_DEFAULT}
        initialRegion={{
          latitude: location.latitude,
          longitude: location.longitude,
          latitudeDelta: 0.0122,
          longitudeDelta: 0.0121,
        }}
        showsUserLocation={true}
        showsMyLocationButton={true}
        loadingEnabled={true}
      >
        {/* User location marker would be shown automatically with showsUserLocation */}
        
        {/* Restaurant markers */}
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
  centered: {
    justifyContent: 'center',
    alignItems: 'center',
    backgroundColor: '#f5f5f5',
  },
  loadingText: {
    fontSize: 16,
    color: '#666',
    textAlign: 'center',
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
