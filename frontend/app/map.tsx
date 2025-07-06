import { useState, useEffect } from 'react'
import { View, StyleSheet, Text } from 'react-native'
import { Redirect } from 'expo-router'
import { supabase } from '../src/api/client'
import { Session } from '@supabase/supabase-js'
import MapScreen from '../src/components/map/MapScreen'

export default function MapPage() {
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
      <View style={[styles.container, styles.centered]}>
        <Text style={styles.loadingText}>Loading...</Text>
      </View>
    )
  }

  if (!session) {
    return <Redirect href="/auth" />
  }

  return <MapScreen />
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
})
