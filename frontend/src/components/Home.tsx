import React from 'react'
import { View, StyleSheet } from 'react-native'
import { Session } from '@supabase/supabase-js'
import RestaurantSwiper from './RestaurantSwiper'

interface Props {
  session: Session
}

export default function Home({ session }: Props) {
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
