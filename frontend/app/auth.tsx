import { useState, useEffect } from 'react'
import { View, StyleSheet } from 'react-native'
import { Redirect } from 'expo-router'
import { supabase } from '../src/api/client'
import { Session } from '@supabase/supabase-js'
import Auth from '../src/components/Auth'

export default function AuthPage() {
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
    return <View style={styles.container} />
  }

  if (session) {
    return <Redirect href="/" />
  }

  const handleAuthSuccess = (userData: any, supabaseSession: any) => {
    setSession(supabaseSession)
  }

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
