import { TextStyle } from 'react-native'

// Each face is loaded under its own family name, so weight comes from the
// family and never from fontWeight — setting both makes Android synthesise.
export const fonts = {
  headingMedium: 'Poppins_500Medium',
  headingSemiBold: 'Poppins_600SemiBold',
  bodyRegular: 'Inter_400Regular',
  bodyMedium: 'Inter_500Medium',
  bodySemiBold: 'Inter_600SemiBold',
} as const

const style = (family: string, size: number, lineHeight: number): TextStyle => ({
  fontFamily: family,
  fontSize: size,
  lineHeight: Math.round(size * lineHeight),
})

export const type = {
  hero: { ...style(fonts.headingSemiBold, 48, 1.1), letterSpacing: -0.96 },
  display: { ...style(fonts.headingSemiBold, 36, 1.2), letterSpacing: -0.72 },
  h1: style(fonts.headingSemiBold, 32, 1.3),
  h2: style(fonts.headingSemiBold, 24, 1.3),
  h3: style(fonts.headingMedium, 20, 1.3),
  h4: style(fonts.headingMedium, 16, 1.4),
  body: style(fonts.bodyRegular, 16, 1.5),
  bodySmall: style(fonts.bodyRegular, 14, 1.5),
  caption: style(fonts.bodyMedium, 12, 1.4),
  button: style(fonts.bodySemiBold, 14, 1),
} satisfies Record<string, TextStyle>
