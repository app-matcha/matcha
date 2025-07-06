import { useLocalSearchParams } from 'expo-router'
import { View, Text, StyleSheet } from 'react-native'

export default function RestaurantDetail() {
  const { id } = useLocalSearchParams<{ id: string }>()

  return (
    <View style={styles.container}>
      <Text style={styles.title}>Restaurant Details</Text>
      <Text style={styles.subtitle}>Restaurant ID: {id}</Text>
      {/* Add your restaurant detail content here */}
    </View>
  )
}

const styles = StyleSheet.create({
  container: {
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
