import React, { useState, useRef } from 'react'
import {
  View,
  Text,
  StyleSheet,
  Animated,
  Dimensions,
  Image,
  PanResponder,
  TouchableOpacity,
  SafeAreaView,
  StatusBar,
  Platform,
} from 'react-native'
import { LinearGradient } from 'expo-linear-gradient'
import BottomNavigation from './BottomNavigation'

const { width: screenWidth, height: screenHeight } = Dimensions.get('window')

interface Restaurant {
  id: string
  name: string
  cuisine: string
  rating: number
  image: string
  distance: string
  description: string
  backgroundColor: string
  priceRange: string
  isVegan: boolean
  isPetFriendly: boolean
}

const mockRestaurants: Restaurant[] = [
  {
    id: '1',
    name: 'Lupita Pizzaria',
    cuisine: 'Italian',
    rating: 4.8,
    image: 'https://dynamic-media-cdn.tripadvisor.com/media/photo-o/1a/cd/15/03/marinara-pepperoni-ananas.jpg?w=1100&h=600&s=1',
    distance: '0.5 km',
    description: 'Authentic Italian cuisine with a modern twist',
    backgroundColor: '#FF6B35',
    priceRange: '$$',
    isVegan: false,
    isPetFriendly: true
  },
  {
    id: '2',
    name: 'Sakura Sushi',
    cuisine: 'Japanese',
    rating: 4.6,
    image: 'https://images.unsplash.com/photo-1579584425555-c3ce17fd4351?w=800',
    distance: '0.8 km',
    description: 'Fresh sushi and traditional Japanese dishes',
    backgroundColor: '#7B68EE',
    priceRange: '$$$',
    isVegan: true,
    isPetFriendly: false
  },
  {
    id: '3',
    name: 'Taco Libre',
    cuisine: 'Mexican',
    rating: 4.7,
    image: 'https://images.unsplash.com/photo-1552332386-f8dd00dc2f85?w=800',
    distance: '1.2 km',
    description: 'Vibrant Mexican flavors and craft cocktails',
    backgroundColor: '#00C896',
    priceRange: '$',
    isVegan: true,
    isPetFriendly: true
  },
  {
    id: '4',
    name: 'Café Paris',
    cuisine: 'French',
    rating: 4.9,
    image: 'https://images.unsplash.com/photo-1506748686214-e9df14d4d9d0?w=800',
    distance: '1.5 km',
    description: 'Charming café with classic French pastries',
    backgroundColor: '#FF6F61',
    priceRange: '$$',
    isVegan: false,
    isPetFriendly: true
  },
  {
    id: '5',
    name: 'Spice Palace',
    cuisine: 'Indian',
    rating: 4.6,
    image: 'https://images.unsplash.com/photo-1565557623262-b51c2513a641?w=800',
    distance: '2.1 km',
    description: 'Authentic Indian spices and traditional curries',
    backgroundColor: '#FF4081',
    priceRange: '$$',
    isVegan: true,
    isPetFriendly: false
  },
  {
    id: '6',
    name: 'Dragon Garden',
    cuisine: 'Chinese',
    rating: 4.5,
    image: 'https://images.unsplash.com/photo-1512058564366-18510be2db19?w=800',
    distance: '1.8 km',
    description: 'Traditional Chinese cuisine with modern flair',
    backgroundColor: '#9C27B0',
    priceRange: '$',
    isVegan: false,
    isPetFriendly: false
  },
  {
    id: '7',
    name: 'Mediterranean Breeze',
    cuisine: 'Greek',
    rating: 4.7,
    image: 'https://images.unsplash.com/photo-1544124499-58912cbddaad?w=800',
    distance: '2.3 km',
    description: 'Fresh Mediterranean flavors by the sea',
    backgroundColor: '#2196F3',
    priceRange: '$$',
    isVegan: true,
    isPetFriendly: true
  },
  {
    id: '8',
    name: 'BBQ Junction',
    cuisine: 'American',
    rating: 4.4,
    image: 'https://images.unsplash.com/photo-1544025162-d76694265947?w=800',
    distance: '1.7 km',
    description: 'Smoky BBQ and classic American comfort food',
    backgroundColor: '#FF5722',
    priceRange: '$$',
    isVegan: false,
    isPetFriendly: true
  },
  {
    id: '9',
    name: 'Seoul Kitchen',
    cuisine: 'Korean',
    rating: 4.8,
    image: 'https://images.unsplash.com/photo-1498654896293-37aacf113fd9?w=800',
    distance: '2.0 km',
    description: 'Authentic Korean BBQ and fermented delights',
    backgroundColor: '#E91E63',
    priceRange: '$$$',
    isVegan: false,
    isPetFriendly: false
  },
  {
    id: '10',
    name: 'Taste of Thailand',
    cuisine: 'Thai',
    rating: 4.6,
    image: 'https://images.unsplash.com/photo-1559847844-d721426d6edc?w=800',
    distance: '1.9 km',
    description: 'Spicy and aromatic Thai street food',
    backgroundColor: '#FF9800',
    priceRange: '$',
    isVegan: true,
    isPetFriendly: false
  },
  {
    id: '11',
    name: 'Pizza Corner',
    cuisine: 'Italian',
    rating: 4.3,
    image: 'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=800',
    distance: '1.1 km',
    description: 'Wood-fired pizzas with fresh toppings',
    backgroundColor: '#4CAF50',
    priceRange: '$',
    isVegan: true,
    isPetFriendly: true
  },
  {
    id: '12',
    name: 'Burger Bros',
    cuisine: 'American',
    rating: 4.2,
    image: 'https://images.unsplash.com/photo-1571091718767-18b5b1457add?w=800',
    distance: '1.4 km',
    description: 'Gourmet burgers with artisanal ingredients',
    backgroundColor: '#FFC107',
    priceRange: '$$',
    isVegan: false,
    isPetFriendly: true
  },
  {
    id: '13',
    name: 'Ramen House',
    cuisine: 'Japanese',
    rating: 4.7,
    image: 'https://images.unsplash.com/photo-1557872943-16a5ac26437e?w=800',
    distance: '2.2 km',
    description: 'Rich broths and handmade noodles',
    backgroundColor: '#673AB7',
    priceRange: '$$',
    isVegan: false,
    isPetFriendly: false
  },
  {
    id: '14',
    name: 'El Mariachi',
    cuisine: 'Mexican',
    rating: 4.5,
    image: 'https://images.unsplash.com/photo-1551504734-5ee1c4a1479b?w=800',
    distance: '1.6 km',
    description: 'Festive atmosphere with authentic Mexican dishes',
    backgroundColor: '#00BCD4',
    priceRange: '$',
    isVegan: true,
    isPetFriendly: true
  },
  {
    id: '15',
    name: 'Falafel King',
    cuisine: 'Middle Eastern',
    rating: 4.4,
    image: 'https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?w=800',
    distance: '2.4 km',
    description: 'Fresh falafel and Mediterranean delights',
    backgroundColor: '#795548',
    priceRange: '$',
    isVegan: true,
    isPetFriendly: false
  },
  {
    id: '16',
    name: 'Noodle Bar',
    cuisine: 'Vietnamese',
    rating: 4.6,
    image: 'https://images.unsplash.com/photo-1582878826629-29b7ad1cdc43?w=800',
    distance: '1.8 km',
    description: 'Aromatic pho and fresh spring rolls',
    backgroundColor: '#607D8B',
    priceRange: '$',
    isVegan: true,
    isPetFriendly: false
  },
  {
    id: '17',
    name: 'Steakhouse Elite',
    cuisine: 'American',
    rating: 4.9,
    image: 'https://images.unsplash.com/photo-1546833999-b9f581a1996d?w=800',
    distance: '3.1 km',
    description: 'Premium cuts and fine dining experience',
    backgroundColor: '#3F51B5',
    priceRange: '$$$',
    isVegan: false,
    isPetFriendly: false
  },
  {
    id: '18',
    name: 'Tapas Luna',
    cuisine: 'Spanish',
    rating: 4.5,
    image: 'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=800',
    distance: '2.7 km',
    description: 'Small plates with big flavors',
    backgroundColor: '#E91E63',
    priceRange: '$$',
    isVegan: false,
    isPetFriendly: true
  },
  {
    id: '19',
    name: 'Gelato Dreams',
    cuisine: 'Italian',
    rating: 4.8,
    image: 'https://images.unsplash.com/photo-1567206563064-6f60f40a2b57?w=800',
    distance: '1.3 km',
    description: 'Artisanal gelato with unique flavors',
    backgroundColor: '#FF4081',
    priceRange: '$$',
    isVegan: true,
    isPetFriendly: true
  }
]

export default function RestaurantSwiper() {
  const [currentIndex, setCurrentIndex] = useState(0)
  const [restaurants] = useState(mockRestaurants)
  const translateX = useRef(new Animated.Value(0)).current
  const rotate = useRef(new Animated.Value(0)).current
  const opacity = useRef(new Animated.Value(1)).current
  const scale = useRef(new Animated.Value(1)).current

  const panResponder = PanResponder.create({
    onMoveShouldSetPanResponder: () => true,
    onPanResponderGrant: () => {
      // Do nothing on grant
    },
    onPanResponderMove: (_, gestureState) => {
      translateX.setValue(gestureState.dx)
      const rotation = gestureState.dx / screenWidth * 10
      rotate.setValue(rotation)
      
      // Add scaling effect
      const scaleValue = 1 - Math.abs(gestureState.dx) / screenWidth * 0.1
      scale.setValue(scaleValue)
    },
    onPanResponderRelease: (_, gestureState) => {
      const threshold = screenWidth * 0.3

      if (Math.abs(gestureState.dx) > threshold) {
        // Swipe away
        const direction = gestureState.dx > 0 ? screenWidth : -screenWidth
        
        Animated.parallel([
          Animated.timing(translateX, {
            toValue: direction,
            duration: 200,
            useNativeDriver: true,
          }),
          Animated.timing(rotate, {
            toValue: gestureState.dx > 0 ? 10 : -10,
            duration: 200,
            useNativeDriver: true,
          }),
          Animated.timing(opacity, {
            toValue: 0,
            duration: 200,
            useNativeDriver: true,
          }),
          Animated.timing(scale, {
            toValue: 0.8,
            duration: 200,
            useNativeDriver: true,
          }),
        ]).start(() => {
          // Reset for next card
          translateX.setValue(0)
          rotate.setValue(0)
          opacity.setValue(1)
          scale.setValue(1)
          setCurrentIndex(prev => (prev + 1) % restaurants.length)
        })
      } else {
        // Snap back
        Animated.parallel([
          Animated.spring(translateX, {
            toValue: 0,
            useNativeDriver: true,
          }),
          Animated.spring(rotate, {
            toValue: 0,
            useNativeDriver: true,
          }),
          Animated.spring(scale, {
            toValue: 1,
            useNativeDriver: true,
          }),
        ]).start()
      }
    },
  })

  const currentRestaurant = restaurants[currentIndex]

  if (!currentRestaurant) {
    return (
      <View style={[styles.container, { backgroundColor: '#1A1A1A' }]}>
        <Text style={styles.noMoreText}>No more restaurants!</Text>
      </View>
    )
  }

  return (
    <SafeAreaView style={[styles.container, { backgroundColor: currentRestaurant.backgroundColor }]}>
      <StatusBar barStyle="light-content" backgroundColor={currentRestaurant.backgroundColor} />

      {/* Content Container - leaves space for bottom nav */}
      <View style={styles.contentContainer}>
        {/* Main Card */}
        <View style={styles.cardContainer}>
          <Animated.View
            {...panResponder.panHandlers}
            style={[
              styles.card,
              {
                transform: [
                  { translateX },
                  { scale },
                  { rotate: rotate.interpolate({
                    inputRange: [-10, 0, 10],
                    outputRange: ['-10deg', '0deg', '10deg'],
                  }) },
                ],
                opacity,
              },
            ]}
          >
            <Image source={{ uri: currentRestaurant.image }} style={styles.image} />
            
            {/* Gradient overlay */}
            <LinearGradient
              colors={['transparent', 'rgba(0,0,0,0.1)', 'rgba(0,0,0,0.8)', 'rgba(0,0,0,0.95)']}
              locations={[0, 0.4, 0.8, 1]}
              style={styles.gradientOverlay}
            />
            
            {/* Content */}
            <View style={styles.cardContent}>
              <View style={styles.restaurantInfo}>
                <Text style={styles.name}>{currentRestaurant.name}</Text>
                <Text style={styles.cuisine}>{currentRestaurant.cuisine} • {currentRestaurant.distance}</Text>
                <View style={styles.infoRow}>
                  <View style={styles.ratingContainer}>
                    <Text style={styles.rating}>⭐ {currentRestaurant.rating}</Text>
                  </View>
                  <View style={styles.badgeContainer}>
                    <View style={styles.priceBadge}>
                      <Text style={styles.priceText}>{currentRestaurant.priceRange}</Text>
                    </View>
                    {currentRestaurant.isVegan && (
                      <View style={styles.veganBadge}>
                        <Text style={styles.badgeText}>🌱</Text>
                      </View>
                    )}
                    {currentRestaurant.isPetFriendly && (
                      <View style={styles.petBadge}>
                        <Text style={styles.badgeText}>🐕</Text>
                      </View>
                    )}
                  </View>
                </View>
              </View>
            </View>

            {/* Swipe Action Overlays */}
            <Animated.View 
              style={[
                styles.actionOverlay,
                styles.likeOverlay,
                {
                  opacity: translateX.interpolate({
                    inputRange: [0, screenWidth * 0.3],
                    outputRange: [0, 1],
                    extrapolate: 'clamp',
                  })
                }
              ]}
            >
              <Text style={styles.actionText}>LIKE</Text>
            </Animated.View>

            <Animated.View 
              style={[
                styles.actionOverlay,
                styles.passOverlay,
                {
                  opacity: translateX.interpolate({
                    inputRange: [-screenWidth * 0.3, 0],
                    outputRange: [1, 0],
                    extrapolate: 'clamp',
                  })
                }
              ]}
            >
              <Text style={styles.actionText}>PASS</Text>
            </Animated.View>
          </Animated.View>
        </View>
      </View>

      {/* Bottom Navigation - Floating over content */}
      <View style={styles.navigationContainer}>
        <BottomNavigation />
      </View>
    </SafeAreaView>
  )
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
  },
  contentContainer: {
    flex: 1,
    paddingBottom: 100, // Space for bottom navigation
  },
  navigationContainer: {
    position: 'absolute',
    bottom: 0,
    left: 0,
    right: 0,
    paddingBottom: 20,
  },
  header: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    paddingHorizontal: 20,
    paddingTop: 10,
    paddingBottom: 15,
  },
  logo: {
    fontSize: 28,
    fontWeight: 'bold',
    color: 'white',
    textShadowColor: 'rgba(0, 0, 0, 0.3)',
    textShadowOffset: { width: 0, height: 1 },
    textShadowRadius: 2,
  },
  menuButton: {
    width: 40,
    height: 40,
    borderRadius: 20,
    backgroundColor: 'rgba(255, 255, 255, 0.2)',
    justifyContent: 'center',
    alignItems: 'center',
  },
  menuIcon: {
    fontSize: 24,
    color: 'white',
    fontWeight: 'bold',
  },
  indicators: {
    flexDirection: 'row',
    justifyContent: 'center',
    paddingHorizontal: 20,
    marginBottom: 20,
  },
  indicator: {
    width: 8,
    height: 8,
    borderRadius: 4,
    backgroundColor: 'rgba(255, 255, 255, 0.4)',
    marginHorizontal: 4,
  },
  activeIndicator: {
    backgroundColor: 'white',
    width: 24,
  },
  cardContainer: {
    paddingHorizontal: 10,
    paddingTop: 10,
  },
  card: {
    width: '100%',
    height: '100%',
    borderRadius: 25,
    overflow: 'hidden',
    backgroundColor: 'white',
    shadowColor: '#000',
    shadowOffset: {
      width: 0,
      height: 10,
    },
    shadowOpacity: 0.3,
    shadowRadius: 20,
    elevation: 10,
  },
  image: {
    width: '100%',
    height: '100%',
  },
  gradientOverlay: {
    position: 'absolute',
    bottom: 0,
    left: 0,
    right: 0,
    height: '60%',
    backgroundColor: 'transparent',
  },
  cardContent: {
    position: 'absolute',
    bottom: 0,
    left: 0,
    right: 0,
    padding: 20,
    backgroundColor: 'transparent',
  },
  restaurantInfo: {
    marginBottom: 0,
  },
  name: {
    fontSize: 32,
    fontWeight: 'bold',
    color: 'white',
    marginBottom: 8,
    textShadowColor: 'rgba(0, 0, 0, 0.5)',
    textShadowOffset: { width: 0, height: 2 },
    textShadowRadius: 4,
  },
  cuisine: {
    fontSize: 18,
    color: 'rgba(255, 255, 255, 0.9)',
    marginBottom: 8,
  },
  ratingContainer: {
    flexDirection: 'row',
    alignItems: 'center',
  },
  rating: {
    fontSize: 16,
    color: 'rgba(255, 255, 255, 0.9)',
    backgroundColor: 'rgba(0, 0, 0, 0.3)',
    paddingHorizontal: 12,
    paddingVertical: 6,
    borderRadius: 15,
  },
  actionOverlay: {
    position: 'absolute',
    top: 0,
    left: 0,
    right: 0,
    bottom: 0,
    justifyContent: 'center',
    alignItems: 'center',
    borderRadius: 25,
  },
  likeOverlay: {
    backgroundColor: 'rgba(0, 200, 150, 0.9)',
  },
  passOverlay: {
    backgroundColor: 'rgba(255, 107, 53, 0.9)',
  },
  actionText: {
    fontSize: 48,
    fontWeight: 'bold',
    color: 'white',
    textShadowColor: 'rgba(0, 0, 0, 0.5)',
    textShadowOffset: { width: 0, height: 2 },
    textShadowRadius: 4,
  },
  noMoreText: {
    fontSize: 24,
    color: 'white',
    textAlign: 'center',
    fontWeight: 'bold',
  },
  infoRow: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    marginTop: 8,
  },
  badgeContainer: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 8,
  },
  priceBadge: {
    backgroundColor: 'rgba(255, 255, 255, 0.9)',
    paddingHorizontal: 8,
    paddingVertical: 4,
    borderRadius: 12,
  },
  priceText: {
    fontSize: 14,
    fontWeight: 'bold',
    color: '#333',
  },
  veganBadge: {
    backgroundColor: 'rgba(76, 175, 80, 0.9)',
    paddingHorizontal: 8,
    paddingVertical: 4,
    borderRadius: 12,
  },
  petBadge: {
    backgroundColor: 'rgba(255, 193, 7, 0.9)',
    paddingHorizontal: 8,
    paddingVertical: 4,
    borderRadius: 12,
  },
  badgeText: {
    fontSize: 12,
    color: 'white',
    fontWeight: 'bold',
  },
})
