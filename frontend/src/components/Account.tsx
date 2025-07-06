import { useState, useEffect } from 'react'
import { StyleSheet, View, Alert, useColorScheme } from 'react-native'
import { Button, Text, Card, Avatar } from '@rneui/themed'
import { Session } from '@supabase/supabase-js'
import { supabase } from '../api/client'

interface Props {
  session: Session
}

export default function Account({ session }: Props) {
  const [loading, setLoading] = useState(true)
  const [username, setUsername] = useState('')
  const [fullName, setFullName] = useState('')
  const [avatarUrl, setAvatarUrl] = useState('')
  const colorScheme = useColorScheme()
  const isDark = colorScheme === 'dark'

  useEffect(() => {
    if (session) getProfile()
  }, [session])

  async function getProfile() {
    try {
      setLoading(true)
      if (!session?.user) throw new Error('No user on the session!')

      const { data, error, status } = await supabase
        .from('profiles')
        .select(`username, full_name, avatar_url`)
        .eq('id', session?.user.id)
        .single()
      if (error && status !== 406) {
        throw error
      }

      if (data) {
        setUsername(data.username)
        setFullName(data.full_name)
        setAvatarUrl(data.avatar_url)
      }
    } catch (error) {
      if (error instanceof Error) {
        Alert.alert(error.message)
      }
    } finally {
      setLoading(false)
    }
  }

  return (
    <View style={styles.container}>
      <Card containerStyle={[styles.card, isDark && styles.cardDark]}>
        <View style={styles.header}>
          <Avatar
            size={80}
            rounded
            source={avatarUrl ? { uri: avatarUrl } : undefined}
            title={fullName ? fullName.charAt(0).toUpperCase() : 'U'}
            containerStyle={styles.avatar}
          />
          <Text h3 style={[styles.welcomeText, isDark && styles.welcomeTextDark]}>
            Welcome back!
          </Text>
          {fullName ? (
            <Text style={[styles.nameText, isDark && styles.nameTextDark]}>{fullName}</Text>
          ) : (
            <Text style={[styles.emailText, isDark && styles.emailTextDark]}>{session.user.email}</Text>
          )}
        </View>

        <View style={styles.infoContainer}>
          <View style={[styles.infoRow, isDark && styles.infoRowDark]}>
            <Text style={[styles.label, isDark && styles.labelDark]}>Email:</Text>
            <Text style={[styles.value, isDark && styles.valueDark]}>{session.user.email}</Text>
          </View>
          {username && (
            <View style={[styles.infoRow, isDark && styles.infoRowDark]}>
              <Text style={[styles.label, isDark && styles.labelDark]}>Username:</Text>
              <Text style={[styles.value, isDark && styles.valueDark]}>{username}</Text>
            </View>
          )}
          <View style={[styles.infoRow, isDark && styles.infoRowDark]}>
            <Text style={[styles.label, isDark && styles.labelDark]}>User ID:</Text>
            <Text style={[styles.value, isDark && styles.valueDark]} numberOfLines={1} ellipsizeMode="middle">
              {session.user.id}
            </Text>
          </View>
        </View>

        <View style={styles.buttonContainer}>
          <Button
            title="Sign Out"
            buttonStyle={styles.signOutButton}
            titleStyle={styles.signOutButtonText}
            onPress={() => supabase.auth.signOut()}
          />
        </View>
      </Card>
    </View>
  )
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    padding: 20,
    justifyContent: 'center',
  },
  card: {
    borderRadius: 15,
    shadowColor: '#000',
    shadowOffset: {
      width: 0,
      height: 4,
    },
    shadowOpacity: 0.2,
    shadowRadius: 8,
    elevation: 12,
    backgroundColor: 'rgba(255, 255, 255, 0.95)',
  },
  header: {
    alignItems: 'center',
    marginBottom: 30,
  },
  avatar: {
    backgroundColor: '#007AFF',
    marginBottom: 15,
  },
  welcomeText: {
    color: '#333',
    marginBottom: 5,
    textAlign: 'center',
  },
  nameText: {
    fontSize: 18,
    color: '#666',
    textAlign: 'center',
  },
  emailText: {
    fontSize: 16,
    color: '#666',
    textAlign: 'center',
  },
  infoContainer: {
    marginBottom: 30,
  },
  infoRow: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    paddingVertical: 10,
    borderBottomWidth: 1,
    borderBottomColor: '#f0f0f0',
  },
  label: {
    fontSize: 16,
    fontWeight: '600',
    color: '#333',
    flex: 1,
  },
  value: {
    fontSize: 16,
    color: '#666',
    flex: 2,
    textAlign: 'right',
  },
  buttonContainer: {
    marginTop: 10,
  },
  signOutButton: {
    backgroundColor: '#dc3545',
    borderRadius: 8,
    paddingVertical: 12,
  },
  signOutButtonText: {
    fontSize: 16,
    fontWeight: 'bold',
  },
  // Dark mode styles
  cardDark: {
    backgroundColor: 'rgba(28, 28, 30, 0.95)',
  },
  welcomeTextDark: {
    color: '#fff',
  },
  nameTextDark: {
    color: '#bbb',
  },
  emailTextDark: {
    color: '#bbb',
  },
  infoRowDark: {
    borderBottomColor: '#333',
  },
  labelDark: {
    color: '#fff',
  },
  valueDark: {
    color: '#bbb',
  },
})
