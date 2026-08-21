import { Tabs } from 'expo-router'
import { ColorValue } from 'react-native'
import { Ionicons } from '@expo/vector-icons'
import { colors, fonts } from '../../src/theme'

const ICONS = {
  '(home)': ['home-outline', 'home'],
  '(taste)': ['heart-outline', 'heart'],
  '(rewards)': ['gift-outline', 'gift'],
  '(profile)': ['person-outline', 'person'],
} as const

export default function TabsLayout() {
  return (
    <Tabs
      screenOptions={{
        headerShown: false,
        tabBarActiveTintColor: colors.sunsetOrange,
        tabBarInactiveTintColor: colors.mediumGray,
        // Family only — the tab bar sizes its own label, and the scale's caption
        // line height clips it.
        tabBarLabelStyle: { fontFamily: fonts.bodyMedium },
      }}
    >
      <Tabs.Screen name="(home)" options={{ title: 'Home', tabBarIcon: icon('(home)') }} />
      <Tabs.Screen name="(taste)" options={{ title: 'My Taste', tabBarIcon: icon('(taste)') }} />
      <Tabs.Screen name="(rewards)" options={{ title: 'Rewards', tabBarIcon: icon('(rewards)') }} />
      <Tabs.Screen name="(profile)" options={{ title: 'Profile', tabBarIcon: icon('(profile)') }} />
    </Tabs>
  )
}

function icon(name: keyof typeof ICONS) {
  const [outline, filled] = ICONS[name]
  function TabIcon({ focused, color }: { focused: boolean; color: ColorValue }) {
    return <Ionicons name={focused ? filled : outline} size={24} color={color} />
  }
  TabIcon.displayName = `TabIcon(${name})`
  return TabIcon
}
