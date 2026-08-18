import { View, Text, StyleSheet } from 'react-native'

export default function Rewards() {
  return (
    <View style={styles.container}>
      <Text style={styles.text}>This is Rewards page</Text>
    </View>
  )
}

const styles = StyleSheet.create({
  container: { flex: 1, alignItems: 'center', justifyContent: 'center' },
  text: { fontSize: 16 },
})
