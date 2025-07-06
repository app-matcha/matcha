import { useState, useEffect } from 'react'
import { View, StyleSheet, Text } from 'react-native'
import { Redirect } from 'expo-router'
import { supabase } from '../src/api/client'
import { Session } from '@supabase/supabase-js'
import Home from '../src/components/Home'
import MapBackground from '../src/components/MapBackground'

export default function Index() {
  const [session, setSession] = useState<Session | null>(null)
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    console.log('Index: Checking session...')
    supabase.auth.getSession().then(({ data: { session }, error }) => {
      console.log('Index: Session check result:', { session: !!session, error })
      setSession(session)
      setLoading(false)
    })

    const { data: { subscription } } = supabase.auth.onAuthStateChange((_event, session) => {
      console.log('Index: Auth state change:', { event: _event, session: !!session })
      setSession(session)
      setLoading(false)
    })

    return () => subscription.unsubscribe()
  }, [])

  console.log('Index: Render state:', { loading, hasSession: !!session })

  if (loading) {
    return (
      <View style={[styles.container, { justifyContent: 'center', alignItems: 'center' }]}>
        <Text>Loading...</Text>
      </View>
    )
  }

  if (!session) {
    console.log('Index: No session, redirecting to auth')
    return <Redirect href="/auth" />
  }

  console.log('Index: Session found, showing Home')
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
