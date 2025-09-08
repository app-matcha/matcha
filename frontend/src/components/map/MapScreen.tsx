import React, { useState, useEffect } from 'react'
import { View, StyleSheet, Text, Platform, ScrollView } from 'react-native'
import * as Location from 'expo-location'
import BottomNavigation from '../BottomNavigation'

// Temporarily disable maps to avoid native module issues
// import MapView, { Marker, PROVIDER_GOOGLE, PROVIDER_DEFAULT } from 'react-native-maps'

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
      {/* Map Placeholder - Full Background */}
      <View style={styles.mapPlaceholder}>
        <Text style={styles.mapTitle}>📍 Map View</Text>
        <Text style={styles.locationText}>
          Your Location: {location.latitude.toFixed(4)}, {location.longitude.toFixed(4)}
        </Text>
        
        {/* Restaurant List */}
        <ScrollView style={styles.restaurantList}>
          <Text style={styles.sectionTitle}>Nearby Restaurants</Text>
          {mockRestaurantLocations.map((restaurant) => (
            <View key={restaurant.id} style={styles.restaurantCard}>
              <Text style={styles.restaurantName}>{restaurant.name}</Text>
              <Text style={styles.restaurantCuisine}>{restaurant.cuisine}</Text>
              <Text style={styles.restaurantRating}>⭐ {restaurant.rating}</Text>
              <Text style={styles.restaurantLocation}>
                📍 {restaurant.coordinate.latitude.toFixed(4)}, {restaurant.coordinate.longitude.toFixed(4)}
              </Text>
            </View>
          ))}
        </ScrollView>
      </View>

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
  mapPlaceholder: {
    flex: 1,
    backgroundColor: '#f0f8ff',
    paddingTop: 60,
    paddingHorizontal: 20,
  },
  mapTitle: {
    fontSize: 24,
    fontWeight: 'bold',
    textAlign: 'center',
    marginBottom: 10,
    color: '#333',
  },
  locationText: {
    fontSize: 14,
    textAlign: 'center',
    marginBottom: 20,
    color: '#666',
  },
  restaurantList: {
    flex: 1,
  },
  sectionTitle: {
    fontSize: 18,
    fontWeight: 'bold',
    marginBottom: 15,
    color: '#333',
  },
  restaurantCard: {
    backgroundColor: 'white',
    padding: 15,
    marginBottom: 10,
    borderRadius: 10,
    shadowColor: '#000',
    shadowOffset: {
      width: 0,
      height: 2,
    },
    shadowOpacity: 0.1,
    shadowRadius: 3.84,
    elevation: 5,
  },
  restaurantName: {
    fontSize: 16,
    fontWeight: 'bold',
    color: '#333',
    marginBottom: 5,
  },
  restaurantCuisine: {
    fontSize: 14,
    color: '#666',
    marginBottom: 5,
  },
  restaurantRating: {
    fontSize: 14,
    color: '#ff6b35',
    marginBottom: 5,
  },
  restaurantLocation: {
    fontSize: 12,
    color: '#999',
  },
  navigationContainer: {
    position: 'absolute',
    bottom: 0,
    left: 0,
    right: 0,
    paddingBottom: 20,
  },
})
