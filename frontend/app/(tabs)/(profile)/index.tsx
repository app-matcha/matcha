import { View, StyleSheet } from 'react-native'
import { useAuth } from '../../../src/auth/AuthProvider'
import Account from '../../../src/components/Account'

export default function AccountPage() {
  const { session } = useAuth()
  if (!session) return null

  return (
    <View style={styles.container}>
      <Account session={session} />
    </View>
  )
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: 'transparent',
  },
})
