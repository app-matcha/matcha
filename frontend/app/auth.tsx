import { useState, useEffect } from 'react'
import { View, StyleSheet, Text } from 'react-native'
import { Redirect } from 'expo-router'
import { supabase } from '../src/api/client'
import { Session } from '@supabase/supabase-js'
import Auth from '../src/components/Auth'

export default function AuthPage() {
  const [session, setSession] = useState<Session | null>(null)
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    console.log('AuthPage: Checking session...')
    supabase.auth.getSession().then(({ data: { session }, error }) => {
      console.log('AuthPage: Session check result:', { session: !!session, error })
      setSession(session)
      setLoading(false)
    })

    const { data: { subscription } } = supabase.auth.onAuthStateChange((_event, session) => {
      console.log('AuthPage: Auth state change:', { event: _event, session: !!session })
      setSession(session)
    })

    return () => subscription.unsubscribe()
  }, [])

  console.log('AuthPage: Render state:', { loading, hasSession: !!session })

  if (loading) {
    return (
      <View style={[styles.container, { justifyContent: 'center', alignItems: 'center' }]}>
        <Text>Loading...</Text>
      </View>
    )
  }

  if (session) {
    console.log('AuthPage: Session found, redirecting to home')
    return <Redirect href="/" />
  }

  const handleAuthSuccess = (userData: any, supabaseSession: any) => {
    console.log('AuthPage: Auth success:', { userData, session: !!supabaseSession })
    setSession(supabaseSession)
  }

  console.log('AuthPage: No session, showing Auth component')
  return (
    <View style={styles.container}>
      <Auth onAuthSuccess={handleAuthSuccess} />
    </View>
  )
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#f8f9fa',
  },
})
