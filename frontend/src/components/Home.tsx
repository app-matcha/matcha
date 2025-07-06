import React from 'react'
import { View, StyleSheet } from 'react-native'
import { Session } from '@supabase/supabase-js'
import RestaurantSwiper from './RestaurantSwiper'

interface Props {}

export default function Home({}: Props) {
  return (
    <View style={styles.container}>
      <RestaurantSwiper />
    </View>
  )
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
  },
})
