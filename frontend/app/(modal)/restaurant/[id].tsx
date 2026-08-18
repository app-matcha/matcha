import { useLocalSearchParams, router } from 'expo-router'
import { View, Text, StyleSheet, TouchableOpacity } from 'react-native'
import { Ionicons } from '@expo/vector-icons'
import { colors, spacing, radius, type } from '../../../src/theme'

export default function RestaurantDetailModal() {
  const { id } = useLocalSearchParams<{ id: string }>()

  return (
    <View style={styles.sheet}>
      <View style={styles.header}>
        <TouchableOpacity style={styles.closeButton} onPress={() => router.back()}>
          <Ionicons name="close" size={20} color={colors.mediumGray} />
        </TouchableOpacity>
      </View>

      <View style={styles.content}>
        <Text style={type.h2}>Restaurant Details</Text>
        <Text style={styles.subtitle}>Restaurant ID: {id}</Text>
      </View>
    </View>
  )
}

const styles = StyleSheet.create({
  sheet: {
    flex: 1,
    backgroundColor: colors.white,
  },
  header: {
    flexDirection: 'row',
    justifyContent: 'flex-end',
    padding: spacing.lg,
    paddingBottom: spacing.sm,
  },
  closeButton: {
    width: 32,
    height: 32,
    borderRadius: radius.pill,
    backgroundColor: colors.softGray,
    justifyContent: 'center',
    alignItems: 'center',
  },
  content: {
    flex: 1,
    padding: spacing.lg,
    justifyContent: 'center',
    alignItems: 'center',
  },
  subtitle: {
    ...type.body,
    color: colors.mediumGray,
  },
})
