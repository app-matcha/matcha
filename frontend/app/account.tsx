import { useState, useEffect } from 'react'
import { View, StyleSheet, Text } from 'react-native'
import { Redirect, router } from 'expo-router'
import { supabase } from '../src/api/client'
import { Session } from '@supabase/supabase-js'
import Account from '../src/components/Account'
import BottomNavigation from '../src/components/BottomNavigation'
import { Button } from '@rneui/themed'

export default function AccountPage() {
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
      <View style={styles.backButtonContainer}>
      </View>
      <Account session={session} />
      
      {/* Bottom Navigation */}
      <View style={styles.navigationContainer}>
        <BottomNavigation backgroundColor="rgba(255, 255, 255, 0.95)" />
      </View>
    </View>
  )
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: 'transparent',
  },
  navigationContainer: {
    paddingBottom: 20,
  },
  backButtonContainer: {
    paddingTop: 50,
    paddingHorizontal: 20,
  },
  backButtonText: {
    fontSize: 16,
    color: '#007AFF',
  },
})
