import React, { useState } from 'react'
import { Alert, StyleSheet, View, KeyboardAvoidingView, Platform, useColorScheme } from 'react-native'
import { Button, Input, Text, Card } from '@rneui/themed'
import { supabase, apiClient } from '../api/client'
import AsyncStorage from '@react-native-async-storage/async-storage'

interface Props {
  onAuthSuccess: (userData: any, supabaseSession: any) => void;
}

export default function Auth({ onAuthSuccess }: Props) {
  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [loading, setLoading] = useState(false)
  const [isSignUp, setIsSignUp] = useState(false)
  const colorScheme = useColorScheme()
  const isDark = colorScheme === 'dark'

  async function signInWithEmail() {
    setLoading(true)
    const { data: { user, session }, error } = await supabase.auth.signInWithPassword({
      email: email,
      password: password,
    })

    if (error) {
      Alert.alert('Sign In Error', error.message)
    } else {
      onAuthSuccess(user, session)
    }
    setLoading(false)
  }

  async function signUpWithEmail() {
    setLoading(true)
    const {
      data: { user, session },
      error,
    } = await supabase.auth.signUp({
      email: email,
      password: password,
    })

    if (error) {
      Alert.alert('Sign Up Error', error.message)
    } else if (!session) {
      Alert.alert('Success!', 'Please check your inbox for email verification!')
    } else {
      onAuthSuccess(user, session)
    }
    setLoading(false)
  }

  const handleSubmit = () => {
    if (!email || !password) {
      Alert.alert('Missing Information', 'Please fill in all fields')
      return
    }
    
    if (password.length < 6) {
      Alert.alert('Invalid Password', 'Password must be at least 6 characters long')
      return
    }

    if (isSignUp) {
      signUpWithEmail()
    } else {
      signInWithEmail()
    }
  }

  return (
    <KeyboardAvoidingView 
      style={styles.container} 
      behavior={Platform.OS === 'ios' ? 'padding' : 'height'}
    >
      <View style={styles.content}>
        <Card containerStyle={[styles.card, isDark && styles.cardDark]}>
          <View style={styles.header}>
            <Text h1 style={[styles.title, isDark && styles.titleDark]}>
              Matcha ☕
            </Text>
            <Text style={[styles.subtitle, isDark && styles.subtitleDark]}>
              {'Taste. Sip. Explore.'}
            </Text>
          </View>

          <View style={styles.form}>
            <Input
              label="Email Address"
              leftIcon={{ 
                type: 'material', 
                name: 'email',
                color: '#007AFF'
              }}
              onChangeText={(text) => setEmail(text)}
              value={email}
              placeholder="Enter your email"
              autoCapitalize="none"
              autoCorrect={false}
              keyboardType="email-address"
              inputStyle={[styles.inputText, isDark && styles.inputTextDark]}
              labelStyle={[styles.inputLabel, isDark && styles.inputLabelDark]}
              containerStyle={styles.inputContainer}
              placeholderTextColor={isDark ? '#999' : '#666'}
            />
            
            <Input
              label="Password"
              leftIcon={{ 
                type: 'material', 
                name: 'lock',
                color: '#007AFF'
              }}
              onChangeText={(text) => setPassword(text)}
              value={password}
              secureTextEntry={true}
              placeholder="Enter your password"
              autoCapitalize="none"
              inputStyle={[styles.inputText, isDark && styles.inputTextDark]}
              labelStyle={[styles.inputLabel, isDark && styles.inputLabelDark]}
              containerStyle={styles.inputContainer}
              placeholderTextColor={isDark ? '#999' : '#666'}
            />

            <Button 
              title={isSignUp ? 'Create Account' : 'Sign In'} 
              disabled={loading} 
              onPress={handleSubmit}
              loading={loading}
              buttonStyle={styles.primaryButton}
              titleStyle={styles.primaryButtonText}
            />

            <View style={styles.divider}>
              <Text style={[styles.dividerText, isDark && styles.dividerTextDark]}>or</Text>
            </View>

            <Button 
              title={isSignUp ? 'Already have an account?' : "Don't have an account?"} 
              type="clear"
              onPress={() => setIsSignUp(!isSignUp)}
              titleStyle={styles.secondaryButtonText}
              buttonStyle={styles.secondaryButton}
            />
          </View>
        </Card>
      </View>
    </KeyboardAvoidingView>
  )
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: 'transparent',
  },
  content: {
    flex: 1,
    justifyContent: 'center',
    padding: 20,
  },
  header: {
    alignItems: 'center',
    marginBottom: 30,
  },
  title: {
    color: '#333',
    fontWeight: 'bold',
    marginBottom: 10,
    textAlign: 'center',
  },
  subtitle: {
    fontSize: 18,
    color: '#666',
    textAlign: 'center',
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
    marginBottom: 20,
    backgroundColor: 'rgba(255, 255, 255, 0.95)',
  },
  form: {
    paddingVertical: 10,
  },
  inputContainer: {
    marginBottom: 10,
  },
  inputLabel: {
    fontSize: 16,
    fontWeight: '600',
    color: '#333',
    marginBottom: 5,
  },
  inputText: {
    fontSize: 16,
    color: '#333',
  },
  primaryButton: {
    backgroundColor: '#007AFF',
    borderRadius: 10,
    paddingVertical: 15,
    marginTop: 20,
    marginBottom: 20,
  },
  primaryButtonText: {
    fontSize: 18,
    fontWeight: 'bold',
  },
  secondaryButton: {
    paddingVertical: 10,
  },
  secondaryButtonText: {
    fontSize: 16,
    color: '#007AFF',
    fontWeight: '600',
  },
  divider: {
    alignItems: 'center',
    marginVertical: 10,
  },
  dividerText: {
    fontSize: 16,
    color: '#999',
    backgroundColor: '#fff',
    paddingHorizontal: 15,
  },
  // Dark mode styles
  cardDark: {
    backgroundColor: 'rgba(28, 28, 30, 0.95)',
  },
  titleDark: {
    color: '#fff',
  },
  subtitleDark: {
    color: '#bbb',
  },
  inputTextDark: {
    color: '#fff',
  },
  inputLabelDark: {
    color: '#fff',
  },
  dividerTextDark: {
    color: '#666',
    backgroundColor: 'rgba(28, 28, 30, 0.95)',
  },
})