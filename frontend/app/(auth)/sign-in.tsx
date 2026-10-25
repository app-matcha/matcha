import { View, StyleSheet } from 'react-native'
import Auth from '../../src/components/Auth'

export default function SignIn() {
  return (
    <View style={styles.container}>
      <Auth onAuthSuccess={() => {}} />
    </View>
  )
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#f8f9fa',
  },
})
