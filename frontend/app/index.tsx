import { useState, useEffect } from 'react'
import { View, StyleSheet, Text } from 'react-native'
import { Redirect } from 'expo-router'
import { supabase } from '../src/api/client'
import { Session } from '@supabase/supabase-js'
import Home from '../src/components/Home'

export default function Index() {
  const [session, setSession] = useState<Session | null>(null)
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    supabase.auth.getSession().then(({ data: { session }, error }) => {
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
      <Home session={session} />
    </View>
  )
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: 'transparent',
  },
})
