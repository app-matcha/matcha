import { View, Text, StyleSheet } from 'react-native'
import { type } from '../../../src/theme'

export default function Taste() {
  return (
    <View style={styles.container}>
      <Text style={styles.text}>This is My Taste page</Text>
    </View>
  )
}

const styles = StyleSheet.create({
  container: { flex: 1, alignItems: 'center', justifyContent: 'center' },
  text: type.body,
})
