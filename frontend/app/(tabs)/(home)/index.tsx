import { View, StyleSheet } from 'react-native'
import { useAuth } from '../../../src/auth/AuthProvider'
import Home from '../../../src/components/Home'

export default function Index() {
  const { session } = useAuth()
  if (!session) return null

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
