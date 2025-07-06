import React from 'react'
import { ScrollView, StyleSheet, View, useColorScheme } from 'react-native'
import { Button, Text, Card, ListItem, Avatar } from '@rneui/themed'
import { router } from 'expo-router'
import { Session } from '@supabase/supabase-js'

interface Props {
  session: Session
}

export default function Home({ session }: Props) {
  const colorScheme = useColorScheme()
  const isDark = colorScheme === 'dark'

  const menuItems = [
    {
      title: 'Find Coffee Shops',
      subtitle: 'Discover new places to get your caffeine fix',
      icon: 'local-cafe',
      onPress: () => {
        // Navigate to coffee shops list
        console.log('Navigate to coffee shops')
      }
    },
    {
      title: 'My Favorites',
      subtitle: 'Your saved coffee spots',
      icon: 'favorite',
      onPress: () => {
        // Navigate to favorites
        console.log('Navigate to favorites')
      }
    },
    {
      title: 'Recent Visits',
      subtitle: 'Places you\'ve been to recently',
      icon: 'history',
      onPress: () => {
        // Navigate to recent visits
        console.log('Navigate to recent visits')
      }
    },
    {
      title: 'Coffee Reviews',
      subtitle: 'Read and write reviews',
      icon: 'rate-review',
      onPress: () => {
        // Navigate to reviews
        console.log('Navigate to reviews')
      }
    }
  ]

  return (
    <ScrollView style={[styles.container, isDark && styles.containerDark]}>
      {/* Header Card */}
      <Card containerStyle={[styles.headerCard, isDark && styles.headerCardDark]}>
        <View style={styles.headerContent}>
          <View style={styles.welcomeSection}>
            <Text h2 style={[styles.welcomeTitle, isDark && styles.welcomeTitleDark]}>
              Welcome to Matcha ☕
            </Text>
            <Text style={[styles.welcomeSubtitle, isDark && styles.welcomeSubtitleDark]}>
              Discover amazing coffee experiences
            </Text>
          </View>
          
          <Button
            title="My Account"
            icon={{
              name: 'person',
              type: 'material',
              size: 20,
              color: 'white',
            }}
            buttonStyle={styles.accountButton}
            onPress={() => router.push('/account')}
          />
        </View>
      </Card>

      {/* Quick Stats Card */}
      <Card containerStyle={[styles.statsCard, isDark && styles.statsCardDark]}>
        <Text h4 style={[styles.sectionTitle, isDark && styles.sectionTitleDark]}>
          Your Coffee Journey
        </Text>
        <View style={styles.statsRow}>
          <View style={styles.statItem}>
            <Text h3 style={[styles.statNumber, isDark && styles.statNumberDark]}>12</Text>
            <Text style={[styles.statLabel, isDark && styles.statLabelDark]}>Visits</Text>
          </View>
          <View style={styles.statItem}>
            <Text h3 style={[styles.statNumber, isDark && styles.statNumberDark]}>5</Text>
            <Text style={[styles.statLabel, isDark && styles.statLabelDark]}>Favorites</Text>
          </View>
          <View style={styles.statItem}>
            <Text h3 style={[styles.statNumber, isDark && styles.statNumberDark]}>8</Text>
            <Text style={[styles.statLabel, isDark && styles.statLabelDark]}>Reviews</Text>
          </View>
        </View>
      </Card>

      {/* Menu Items */}
      <Card containerStyle={[styles.menuCard, isDark && styles.menuCardDark]}>
        <Text h4 style={[styles.sectionTitle, isDark && styles.sectionTitleDark]}>
          Explore
        </Text>
        {menuItems.map((item, index) => (
          <ListItem
            key={index}
            onPress={item.onPress}
            containerStyle={[styles.menuItem, isDark && styles.menuItemDark]}
            bottomDivider={index < menuItems.length - 1}
          >
            <Avatar
              icon={{
                name: item.icon,
                type: 'material',
                color: '#007AFF',
              }}
              containerStyle={styles.menuIcon}
            />
            <ListItem.Content>
              <ListItem.Title style={[styles.menuTitle, isDark && styles.menuTitleDark]}>
                {item.title}
              </ListItem.Title>
              <ListItem.Subtitle style={[styles.menuSubtitle, isDark && styles.menuSubtitleDark]}>
                {item.subtitle}
              </ListItem.Subtitle>
            </ListItem.Content>
            <ListItem.Chevron color={isDark ? '#bbb' : '#666'} />
          </ListItem>
        ))}
      </Card>

      {/* Featured Coffee Shop */}
      <Card containerStyle={[styles.featuredCard, isDark && styles.featuredCardDark]}>
        <Text h4 style={[styles.sectionTitle, isDark && styles.sectionTitleDark]}>
          Featured Today
        </Text>
        <View style={styles.featuredContent}>
          <Avatar
            size={60}
            rounded
            source={{ uri: 'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?w=150' }}
            containerStyle={styles.featuredImage}
          />
          <View style={styles.featuredInfo}>
            <Text style={[styles.featuredName, isDark && styles.featuredNameDark]}>
              Blue Bottle Coffee
            </Text>
            <Text style={[styles.featuredDescription, isDark && styles.featuredDescriptionDark]}>
              Artisanal coffee roasted to perfection
            </Text>
            <Text style={[styles.featuredDistance, isDark && styles.featuredDistanceDark]}>
              📍 0.5 miles away
            </Text>
          </View>
        </View>
        <Button
          title="Visit Shop"
          buttonStyle={styles.visitButton}
          onPress={() => router.push('/restaurant/1')}
        />
      </Card>
    </ScrollView>
  )
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#f8f9fa',
  },
  containerDark: {
    backgroundColor: '#000',
  },
  headerCard: {
    borderRadius: 15,
    marginHorizontal: 15,
    marginTop: 20,
    backgroundColor: 'rgba(255, 255, 255, 0.95)',
  },
  headerCardDark: {
    backgroundColor: 'rgba(28, 28, 30, 0.95)',
  },
  headerContent: {
    alignItems: 'center',
  },
  welcomeSection: {
    alignItems: 'center',
    marginBottom: 20,
  },
  welcomeTitle: {
    color: '#333',
    textAlign: 'center',
    marginBottom: 8,
  },
  welcomeTitleDark: {
    color: '#fff',
  },
  welcomeSubtitle: {
    fontSize: 16,
    color: '#666',
    textAlign: 'center',
  },
  welcomeSubtitleDark: {
    color: '#bbb',
  },
  accountButton: {
    backgroundColor: '#007AFF',
    borderRadius: 25,
    paddingHorizontal: 30,
    paddingVertical: 12,
  },
  statsCard: {
    borderRadius: 15,
    marginHorizontal: 15,
    marginTop: 15,
    backgroundColor: 'rgba(255, 255, 255, 0.95)',
  },
  statsCardDark: {
    backgroundColor: 'rgba(28, 28, 30, 0.95)',
  },
  sectionTitle: {
    color: '#333',
    marginBottom: 15,
    textAlign: 'center',
  },
  sectionTitleDark: {
    color: '#fff',
  },
  statsRow: {
    flexDirection: 'row',
    justifyContent: 'space-around',
  },
  statItem: {
    alignItems: 'center',
  },
  statNumber: {
    color: '#007AFF',
    fontWeight: 'bold',
  },
  statNumberDark: {
    color: '#007AFF',
  },
  statLabel: {
    fontSize: 14,
    color: '#666',
    marginTop: 5,
  },
  statLabelDark: {
    color: '#bbb',
  },
  menuCard: {
    borderRadius: 15,
    marginHorizontal: 15,
    marginTop: 15,
    backgroundColor: 'rgba(255, 255, 255, 0.95)',
  },
  menuCardDark: {
    backgroundColor: 'rgba(28, 28, 30, 0.95)',
  },
  menuItem: {
    paddingVertical: 15,
    backgroundColor: 'transparent',
  },
  menuItemDark: {
    backgroundColor: 'transparent',
  },
  menuIcon: {
    backgroundColor: '#f0f8ff',
  },
  menuTitle: {
    fontSize: 16,
    fontWeight: '600',
    color: '#333',
  },
  menuTitleDark: {
    color: '#fff',
  },
  menuSubtitle: {
    fontSize: 14,
    color: '#666',
    marginTop: 4,
  },
  menuSubtitleDark: {
    color: '#bbb',
  },
  featuredCard: {
    borderRadius: 15,
    marginHorizontal: 15,
    marginTop: 15,
    marginBottom: 30,
    backgroundColor: 'rgba(255, 255, 255, 0.95)',
  },
  featuredCardDark: {
    backgroundColor: 'rgba(28, 28, 30, 0.95)',
  },
  featuredContent: {
    flexDirection: 'row',
    alignItems: 'center',
    marginBottom: 15,
  },
  featuredImage: {
    marginRight: 15,
  },
  featuredInfo: {
    flex: 1,
  },
  featuredName: {
    fontSize: 18,
    fontWeight: '600',
    color: '#333',
    marginBottom: 4,
  },
  featuredNameDark: {
    color: '#fff',
  },
  featuredDescription: {
    fontSize: 14,
    color: '#666',
    marginBottom: 4,
  },
  featuredDescriptionDark: {
    color: '#bbb',
  },
  featuredDistance: {
    fontSize: 12,
    color: '#007AFF',
  },
  featuredDistanceDark: {
    color: '#007AFF',
  },
  visitButton: {
    backgroundColor: '#28a745',
    borderRadius: 8,
    paddingVertical: 12,
  },
})
