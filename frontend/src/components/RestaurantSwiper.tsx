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
import { VideoView, useVideoPlayer } from 'expo-video'
import { router } from 'expo-router'
import BottomNavigation from './BottomNavigation'

const { width: screenWidth, height: screenHeight } = Dimensions.get('window')

interface Restaurant {
  id: string
  name: string
  cuisine: string
  rating: number
  media: Array<{
    type: 'image' | 'video'
    uri: string
    thumbnail?: string // For videos, optional thumbnail image
  }>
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
    media: [
      { type: 'image', uri: 'https://images.pexels.com/photos/19968430/pexels-photo-19968430.jpeg' },
      { type: 'video', uri: 'https://videos.pexels.com/video-files/6603838/6603838-uhd_1440_2560_25fps.mp4', thumbnail: 'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=800' },
      { type: 'image', uri: 'https://images.unsplash.com/photo-1574071318508-1cdbab80d002?w=800' },
      { type: 'video', uri: 'https://videos.pexels.com/video-files/6091108/6091108-uhd_1440_2732_30fps.mp4', thumbnail: 'https://images.unsplash.com/photo-1574071318508-1cdbab80d002?w=800' }
    ],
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
    media: [
      { type: 'image', uri: 'https://images.unsplash.com/photo-1579584425555-c3ce17fd4351?w=800' },
      { type: 'video', uri: 'https://videos.pexels.com/video-files/3298011/3298011-uhd_1440_2732_25fps.mp4', thumbnail: 'https://images.unsplash.com/photo-1579584425555-c3ce17fd4351?w=800' },
      { type: 'image', uri: 'https://images.unsplash.com/photo-1553621042-f6e147245754?w=800' },
      { type: 'video', uri: 'https://videos.pexels.com/video-files/8908652/8908652-hd_1080_1920_25fps.mp4', thumbnail: 'https://images.unsplash.com/photo-1553621042-f6e147245754?w=800' }
    ],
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
    media: [
      { type: 'image', uri: 'https://images.unsplash.com/photo-1552332386-f8dd00dc2f85?w=800' },
      { type: 'video', uri: 'https://videos.pexels.com/video-files/7772227/7772227-hd_1080_1920_24fps.mp4', thumbnail: 'https://images.unsplash.com/photo-1552332386-f8dd00dc2f85?w=800' },
      { type: 'image', uri: 'https://images.unsplash.com/photo-1551504734-5ee1c4a1479b?w=800' }
    ],
    distance: '1.2 km',
    description: 'Vibrant Mexican flavors and craft cocktails',
    backgroundColor: '#00C896',
    priceRange: '$',
    isVegan: true,
    isPetFriendly: true
  },
  {
    id: '4',
    name: 'Café Cubano',
    cuisine: 'Coffee',
    rating: 4.9,
    media: [
      { type: 'image', uri: 'https://plus.unsplash.com/premium_photo-1664191866501-5e7ad9f07a1a' },
      { type: 'video', uri: 'https://videos.pexels.com/video-files/4318550/4318550-hd_1080_1920_30fps.mp4', thumbnail: 'https://images.unsplash.com/photo-1554118811-1e0d58224f24?w=800' },
      { type: 'image', uri: 'https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=800' },
    ],
    distance: '0.3 km',
    description: 'Freshly brewed coffee and artisanal pastries',
    backgroundColor: '#8B4513',
    priceRange: '$$$',
    isVegan: false,
    isPetFriendly: false
  },
  {
    id: '5',
    name: 'Green Garden',
    cuisine: 'Vegan',
    rating: 4.5,
    media: [
      { type: 'image', uri: 'https://images.unsplash.com/photo-1623428187969-5da2dcea5ebf' },
      { type: 'video', uri: 'https://videos.pexels.com/video-files/30117093/12916360_1080_1920_25fps.mp4', thumbnail: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=800' },
    ],
    distance: '1.5 km',
    description: 'Plant-based cuisine that\'s good for you and the planet',
    backgroundColor: '#228B22',
    priceRange: '$$',
    isVegan: true,
    isPetFriendly: true
  },
]

export default function RestaurantSwiper() {
  const [currentIndex, setCurrentIndex] = useState(0)
  const [currentImageIndex, setCurrentImageIndex] = useState(0)
  const [restaurants] = useState(mockRestaurants)
  const translateX = useRef(new Animated.Value(0)).current
  const rotate = useRef(new Animated.Value(0)).current
  const opacity = useRef(new Animated.Value(1)).current
  const scale = useRef(new Animated.Value(1)).current
  const imageOpacity = useRef(new Animated.Value(1)).current

  // Reset image index when restaurant changes
  const currentRestaurant = restaurants[currentIndex]
  
  // Create video player for current video
  const currentMedia = currentRestaurant?.media[currentImageIndex]
  const player = useVideoPlayer(
    currentMedia?.type === 'video' ? currentMedia.uri : '',
    (player) => {
      player.loop = true
      player.muted = true
    }
  )
  
  // Reset image index when switching restaurants
  React.useEffect(() => {
    setCurrentImageIndex(0)
    imageOpacity.setValue(1)
  }, [currentIndex])

  // Handle video playback when media changes
  React.useEffect(() => {
    if (currentMedia?.type === 'video') {
      player.replaceAsync(currentMedia.uri).then(() => {
        player.play()
      })
    }
  }, [currentImageIndex, currentIndex, currentMedia, player])

  const handleImageNavigation = (side: 'left' | 'right') => {
    if (!currentRestaurant?.media || currentRestaurant.media.length <= 1) return
    
    // Animate image transition
    Animated.sequence([
      Animated.timing(imageOpacity, {
        toValue: 0.7,
        duration: 100,
        useNativeDriver: true,
      }),
      Animated.timing(imageOpacity, {
        toValue: 1,
        duration: 150,
        useNativeDriver: true,
      }),
    ]).start()
    
    if (side === 'right') {
      setCurrentImageIndex((prev) => 
        prev >= currentRestaurant.media.length - 1 ? 0 : prev + 1
      )
    } else {
      setCurrentImageIndex((prev) => 
        prev <= 0 ? currentRestaurant.media.length - 1 : prev - 1
      )
    }
  }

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
      const upwardThreshold = -100 // Negative for upward swipe

      // Check for upward swipe (swipe up to view restaurant details)
      if (gestureState.dy < upwardThreshold && Math.abs(gestureState.dx) < 50) {
        // Navigate to restaurant detail modal (comes from bottom)
        router.push(`/(modal)/restaurant/${currentRestaurant.id}`)
        return
      }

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
            {/* Image/Video container with navigation */}
            <View style={styles.imageContainer}>
              {currentRestaurant.media[currentImageIndex]?.type === 'video' ? (
                <VideoView
                  player={player}
                  style={styles.video}
                  fullscreenOptions={{ enable: false }}
                  allowsPictureInPicture={false}
                  contentFit="cover"
                />
              ) : (
                <Animated.Image 
                  source={{ uri: currentRestaurant.media[currentImageIndex]?.uri }} 
                  style={[styles.image, { opacity: imageOpacity }]} 
                  resizeMode="cover"
                />
              )}
              
              {/* Progression bar - only show if more than 1 media item */}
              {currentRestaurant.media.length > 1 && (
                <View style={styles.progressionContainer}>
                  {currentRestaurant.media.map((mediaItem, index) => (
                    <View
                      key={index}
                      style={[
                        styles.progressionDot,
                        { 
                          backgroundColor: index === currentImageIndex ? '#fff' : 'rgba(255,255,255,0.4)',
                          width: `${100 / currentRestaurant.media.length}%`,
                        }
                      ]}
                    />
                  ))}
                </View>
              )}
              
              {/* Left navigation area - only show if more than 1 media item */}
              {currentRestaurant.media.length > 1 && (
                <TouchableOpacity
                  style={[styles.navigationArea, styles.leftNavigationArea]}
                  onPress={() => handleImageNavigation('left')}
                  activeOpacity={0.7}
                />
              )}
              
              {/* Right navigation area - only show if more than 1 media item */}
              {currentRestaurant.media.length > 1 && (
                <TouchableOpacity
                  style={[styles.navigationArea, styles.rightNavigationArea]}
                  onPress={() => handleImageNavigation('right')}
                  activeOpacity={0.7}
                />
              )}
            </View>
            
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
                
                {/* Swipe up indicator */}
                <View style={styles.swipeIndicator}>
                  <Text style={styles.swipeText}>↑ Swipe up for details</Text>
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
    backgroundColor: '#f0f0f0',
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
  },
  badgeChild: {
    marginRight: 8,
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
  swipeIndicator: {
    marginTop: 16,
    alignItems: 'center',
    paddingVertical: 8,
  },
  swipeText: {
    fontSize: 14,
    color: 'rgba(255, 255, 255, 0.7)',
    fontWeight: '500',
    textAlign: 'center',
  },
  imageContainer: {
    position: 'relative',
    width: '100%',
    height: '100%',
  },
  progressionContainer: {
    position: 'absolute',
    top: 16,
    left: 16,
    right: 16,
    flexDirection: 'row',
    zIndex: 2,
    paddingHorizontal: 4,
  },
  progressionDot: {
    height: 3,
    borderRadius: 2,
    flex: 1,
    shadowColor: '#000',
    shadowOffset: {
      width: 0,
      height: 1,
    },
    shadowOpacity: 0.3,
    shadowRadius: 2,
    elevation: 2,
  },
  navigationArea: {
    position: 'absolute',
    top: 0,
    bottom: 0,
    width: '40%',
    zIndex: 1,
  },
  leftNavigationArea: {
    left: 0,
  },
  rightNavigationArea: {
    right: 0,
  },
  video: {
    width: '100%',
    height: '100%',
    backgroundColor: '#000',
  },
})
