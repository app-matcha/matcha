import { useLocalSearchParams, router } from 'expo-router'
import { View, Text, StyleSheet, TouchableOpacity, StatusBar, Dimensions, Pressable } from 'react-native'

const { height: screenHeight } = Dimensions.get('window')

export default function RestaurantDetailModal() {
  const { id } = useLocalSearchParams<{ id: string }>()

  return (
    <View style={styles.modalContainer}>
      <StatusBar barStyle="light-content" backgroundColor="transparent" translucent />
      
      {/* Background overlay - fully transparent, tapping dismisses modal */}
      <Pressable 
        style={styles.overlay} 
        onPress={() => router.back()}
      />
      
      {/* Modal Content */}
      <View style={styles.modalContent}>
        {/* Drag indicator */}
        <View style={styles.dragIndicator} />
        
        {/* Header with close button */}
        <View style={styles.header}>
          <TouchableOpacity 
            style={styles.closeButton} 
            onPress={() => router.back()}
          >
            <Text style={styles.closeButtonText}>✕</Text>
          </TouchableOpacity>
        </View>

        {/* Content */}
        <View style={styles.content}>
          <Text style={styles.title}>Restaurant Details</Text>
          <Text style={styles.subtitle}>Restaurant ID: {id}</Text>
          {/* Add your restaurant detail content here */}
        </View>
      </View>
    </View>
  )
}

const styles = StyleSheet.create({
  modalContainer: {
    flex: 1,
    justifyContent: 'flex-end',
    backgroundColor: 'transparent', // Ensure background is transparent
  },
  overlay: {
    position: 'absolute',
    top: 0,
    left: 0,
    right: 0,
    bottom: 0,
    backgroundColor: 'transparent', // Fully transparent
  },
  modalContent: {
    backgroundColor: 'white',
    borderTopLeftRadius: 20,
    borderTopRightRadius: 20,
    minHeight: screenHeight * 0.8,
    maxHeight: screenHeight * 0.95,
    zIndex: 1,
    elevation: 10, // For Android shadow
  },
  dragIndicator: {
    width: 40,
    height: 4,
    backgroundColor: '#ccc',
    borderRadius: 2,
    alignSelf: 'center',
    marginTop: 12,
    marginBottom: 8,
  },
  header: {
    flexDirection: 'row',
    justifyContent: 'flex-end',
    padding: 20,
    paddingBottom: 10,
  },
  closeButton: {
    width: 32,
    height: 32,
    borderRadius: 16,
    backgroundColor: '#f0f0f0',
    justifyContent: 'center',
    alignItems: 'center',
  },
  closeButtonText: {
    fontSize: 18,
    fontWeight: 'bold',
    color: '#666',
  },
  content: {
    flex: 1,
    padding: 20,
    justifyContent: 'center',
    alignItems: 'center',
  },
  title: {
    fontSize: 24,
    fontWeight: 'bold',
    marginBottom: 10,
  },
  subtitle: {
    fontSize: 16,
    color: '#666',
  },
})
