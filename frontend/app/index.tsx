import { useState, useEffect } from 'react'
import { View, StyleSheet } from 'react-native'
import { Redirect } from 'expo-router'
import { supabase } from '../src/api/client'
import { Session } from '@supabase/supabase-js'
import Account from '../src/components/Account'
import MapBackground from '../src/components/MapBackground'

export default function Index() {
  const [session, setSession] = useState<Session | null>(null)
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    supabase.auth.getSession().then(({ data: { session } }) => {
      setSession(session)
      setLoading(false)
    })

    const { data: { subscription } } = supabase.auth.onAuthStateChange((_event, session) => {
      setSession(session)
      setLoading(false)
    })

    return () => subscription.unsubscribe()
  }, [])

  if (loading) {
    return <View style={styles.container} />
  }

  if (!session) {
    return <Redirect href="/auth" />
  }

  return (
    <MapBackground>
      <View style={styles.container}>
        <Account session={session} />
      </View>
    </MapBackground>
  )
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: 'transparent',
  },
})
