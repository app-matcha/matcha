import { NativeTabs } from 'expo-router/unstable-native-tabs'
import { colors, fonts } from '../../src/theme'

// Icons are the platform's own, not components: SF Symbols on iOS, Material
// Symbols on Android. That is the whole point of native tabs — @expo/vector-icons
// would put a drawn image back inside a real UITabBarController.
export default function TabsLayout() {
  return (
    <NativeTabs tintColor={colors.sunsetOrange} labelStyle={{ fontFamily: fonts.bodyMedium }}>
      <NativeTabs.Trigger name="(home)">
        <NativeTabs.Trigger.Label>Home</NativeTabs.Trigger.Label>
        <NativeTabs.Trigger.Icon
          sf={{ default: 'house', selected: 'house.fill' }}
          md="home"
        />
      </NativeTabs.Trigger>

      <NativeTabs.Trigger name="(taste)">
        <NativeTabs.Trigger.Label>My Taste</NativeTabs.Trigger.Label>
        <NativeTabs.Trigger.Icon
          sf={{ default: 'heart', selected: 'heart.fill' }}
          md={{ default: 'favorite_border', selected: 'favorite' }}
        />
      </NativeTabs.Trigger>

      <NativeTabs.Trigger name="(rewards)">
        <NativeTabs.Trigger.Label>Rewards</NativeTabs.Trigger.Label>
        <NativeTabs.Trigger.Icon
          sf={{ default: 'gift', selected: 'gift.fill' }}
          md="card_giftcard"
        />
      </NativeTabs.Trigger>

      <NativeTabs.Trigger name="(profile)">
        <NativeTabs.Trigger.Label>Profile</NativeTabs.Trigger.Label>
        <NativeTabs.Trigger.Icon
          sf={{ default: 'person', selected: 'person.fill' }}
          md={{ default: 'person_outline', selected: 'person' }}
        />
      </NativeTabs.Trigger>
    </NativeTabs>
  )
}
