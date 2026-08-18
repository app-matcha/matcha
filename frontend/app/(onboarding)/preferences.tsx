import { View, Text, StyleSheet } from 'react-native'

export default function Preferences() {
  return (
    <View style={styles.container}>
      <Text style={styles.text}>This is Preferences page</Text>
    </View>
  )
}

const styles = StyleSheet.create({
  container: { flex: 1, alignItems: 'center', justifyContent: 'center' },
  text: { fontSize: 16 },
})
