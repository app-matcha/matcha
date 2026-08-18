import { TextStyle } from 'react-native'

const heading = (size: number, lineHeight: number, weight: TextStyle['fontWeight']): TextStyle => ({
  fontSize: size,
  lineHeight: Math.round(size * lineHeight),
  fontWeight: weight,
})

export const type = {
  display: heading(36, 1.2, '600'),
  h1: heading(32, 1.3, '600'),
  h2: heading(24, 1.3, '600'),
  h3: heading(20, 1.3, '500'),
  h4: heading(16, 1.4, '500'),
  body: { fontSize: 16, lineHeight: 24, fontWeight: '400' },
  bodySmall: { fontSize: 14, lineHeight: 21, fontWeight: '400' },
  caption: { fontSize: 12, lineHeight: 17, fontWeight: '500' },
  button: { fontSize: 14, lineHeight: 14, fontWeight: '600' },
} satisfies Record<string, TextStyle>
