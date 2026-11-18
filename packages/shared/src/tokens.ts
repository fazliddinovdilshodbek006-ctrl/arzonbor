export const colors = {
  primary: '#2F6B4F',
  primaryHover: '#245740',
  primaryTint: '#E8F1EC',
  ink: '#1B1D1F',
  mutedDark: '#585D62',
  muted: '#8A8F94',
  disabledBg: '#DCE4E1',
  disabledText: '#9AA8A2',
  surface: '#ffffff',
  surfaceAlt: '#F6F6FA',
  background: '#EEF0EF',
  border: '#ECEFEE',
  borderAlt: '#F0F0F3',
  borderStrong: '#D9DCDB',
  tabInactive: '#B7BBBE',
  danger: '#E5484D',
  // Reserved for the cheapest price, the "Jami" total and discount emphasis
  // ONLY — never a general UI color or a button. See the design handoff
  // README's "Revision 5" section.
  amber: '#F5B93C',
  amberTint: '#FFEFD6',
  amberTintSoft: '#FFF7EA',
  onAmber: '#4A3200',
} as const;

export const radii = {
  sm: 12,
  md: 16,
  lg: 20,
  xl: 26,
} as const;

export const spacing = {
  xs: 8,
  sm: 12,
  md: 16,
  lg: 20,
  xl: 28,
} as const;

export const fontFamily = "'Nunito', -apple-system, sans-serif";
