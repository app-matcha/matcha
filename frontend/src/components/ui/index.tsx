import React from 'react'
import {
  ActivityIndicator,
  Image,
  Pressable,
  StyleProp,
  StyleSheet,
  Text as RNText,
  TextInput,
  TextProps as RNTextProps,
  TextStyle,
  View,
  ViewStyle,
} from 'react-native'
import { MaterialIcons } from '@expo/vector-icons'
import { fonts, type } from '../../theme'

/**
 * Lightweight in-house UI primitives.
 *
 * These replace the subset of `@rneui/themed` the app used (Text/Button/Card/
 * Avatar/Input). React Native Elements is not React 19-ready — its themed
 * components lose their prop types under the React 19 JSX runtime required by
 * Expo SDK 57 — so we own these instead. They intentionally mirror the small
 * slice of the @rneui API the screens depended on to keep call sites unchanged.
 */

// ---------- Text ----------
export interface TextProps extends RNTextProps {
  h1?: boolean
  h3?: boolean
}

export function Text({ h1, h3, style, ...rest }: TextProps) {
  return <RNText style={[textStyles.base, h1 && textStyles.h1, h3 && textStyles.h3, style]} {...rest} />
}

const textStyles = StyleSheet.create({
  base: type.body,
  h1: type.display,
  h3: type.h2,
})

// ---------- Button ----------
export interface ButtonProps {
  title: string
  onPress?: () => void
  loading?: boolean
  disabled?: boolean
  type?: 'solid' | 'clear'
  buttonStyle?: StyleProp<ViewStyle>
  titleStyle?: StyleProp<TextStyle>
}

export function Button({ title, onPress, loading, disabled, type = 'solid', buttonStyle, titleStyle }: ButtonProps) {
  const isClear = type === 'clear'
  return (
    <Pressable
      onPress={onPress}
      disabled={disabled || loading}
      style={({ pressed }) => [
        btnStyles.base,
        !isClear && btnStyles.solid,
        (disabled || loading) && btnStyles.disabled,
        pressed && btnStyles.pressed,
        buttonStyle,
      ]}
    >
      {loading ? (
        <ActivityIndicator color={isClear ? '#2089dc' : '#fff'} />
      ) : (
        <Text style={[isClear ? btnStyles.clearTitle : btnStyles.solidTitle, titleStyle]}>{title}</Text>
      )}
    </Pressable>
  )
}

const btnStyles = StyleSheet.create({
  base: { alignItems: 'center', justifyContent: 'center', borderRadius: 3, paddingVertical: 8, paddingHorizontal: 16 },
  solid: { backgroundColor: '#2089dc' },
  disabled: { opacity: 0.6 },
  pressed: { opacity: 0.8 },
  solidTitle: { ...type.button, color: '#fff' },
  clearTitle: { ...type.button, color: '#2089dc' },
})

// ---------- Card ----------
export interface CardProps {
  children?: React.ReactNode
  containerStyle?: StyleProp<ViewStyle>
}

export function Card({ children, containerStyle }: CardProps) {
  return <View style={[cardStyles.container, containerStyle]}>{children}</View>
}

const cardStyles = StyleSheet.create({
  // Mirrors @rneui Card's default padding/margin so existing containerStyle
  // overrides (radius/background/shadow) land on the same box model.
  container: { backgroundColor: '#fff', borderRadius: 3, padding: 15, margin: 15 },
})

// ---------- Avatar ----------
export interface AvatarProps {
  size?: number
  rounded?: boolean
  title?: string
  source?: { uri: string }
  containerStyle?: StyleProp<ViewStyle>
}

export function Avatar({ size = 40, rounded, title, source, containerStyle }: AvatarProps) {
  const dims = { width: size, height: size, borderRadius: rounded ? size / 2 : 0 }
  return (
    <View style={[avatarStyles.container, dims, containerStyle]}>
      {source?.uri ? (
        <Image source={{ uri: source.uri }} style={[avatarStyles.image, dims]} />
      ) : (
        <Text style={[avatarStyles.title, { fontSize: size * 0.4, lineHeight: size * 0.5 }]}>{title}</Text>
      )}
    </View>
  )
}

const avatarStyles = StyleSheet.create({
  container: { alignItems: 'center', justifyContent: 'center', overflow: 'hidden', backgroundColor: '#bdbdbd' },
  image: { resizeMode: 'cover' },
  title: { color: '#fff', fontFamily: fonts.headingSemiBold },
})

// ---------- Input ----------
export interface InputProps {
  label?: string
  leftIcon?: { type?: string; name: React.ComponentProps<typeof MaterialIcons>['name']; color?: string; size?: number }
  value?: string
  onChangeText?: (text: string) => void
  placeholder?: string
  placeholderTextColor?: string
  secureTextEntry?: boolean
  autoCapitalize?: 'none' | 'sentences' | 'words' | 'characters'
  autoCorrect?: boolean
  keyboardType?: 'default' | 'email-address' | 'numeric' | 'phone-pad'
  inputStyle?: StyleProp<TextStyle>
  labelStyle?: StyleProp<TextStyle>
  containerStyle?: StyleProp<ViewStyle>
}

export function Input({ label, leftIcon, inputStyle, labelStyle, containerStyle, ...textInputProps }: InputProps) {
  return (
    <View style={[inputStyles.container, containerStyle]}>
      {label ? <Text style={[inputStyles.label, labelStyle]}>{label}</Text> : null}
      <View style={inputStyles.field}>
        {leftIcon ? (
          <MaterialIcons
            name={leftIcon.name}
            color={leftIcon.color ?? '#666'}
            size={leftIcon.size ?? 22}
            style={inputStyles.icon}
          />
        ) : null}
        <TextInput style={[inputStyles.input, inputStyle]} {...textInputProps} />
      </View>
    </View>
  )
}

const inputStyles = StyleSheet.create({
  container: { paddingHorizontal: 4 },
  label: { ...type.button, color: '#86939e', marginBottom: 4 },
  field: { flexDirection: 'row', alignItems: 'center', borderBottomWidth: 1, borderBottomColor: '#86939e' },
  icon: { marginRight: 8 },
  input: { ...type.body, flex: 1, paddingVertical: 8 },
})
