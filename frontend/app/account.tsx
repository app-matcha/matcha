import { useState, useEffect } from 'react'
import { View, StyleSheet } from 'react-native'
import { Redirect, router } from 'expo-router'
import { supabase } from '../src/api/client'
import { Session } from '@supabase/supabase-js'
import Account from '../src/components/Account'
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
    return <View style={styles.container} />
  }

  if (!session) {
    return <Redirect href="/auth" />
  }

  return (
    <View style={styles.container}>
      <View style={styles.backButtonContainer}>
        <Button
          title="← Back to Home"
          type="clear"
          onPress={() => router.back()}
          titleStyle={styles.backButtonText}
        />
      </View>
      <Account session={session} />
    </View>
  )
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: 'transparent',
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
