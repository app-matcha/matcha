import { AppState, AppStateStatus, Platform } from 'react-native'
import { QueryClient, focusManager } from '@tanstack/react-query'

export const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      staleTime: 30_000,
      retry: 2,
    },
  },
})

// React Query listens for window focus, which does not exist on native — without
// this, refetch-on-foreground never fires.
focusManager.setEventListener((handleFocus) => {
  const sub = AppState.addEventListener('change', (status: AppStateStatus) => {
    if (Platform.OS !== 'web') handleFocus(status === 'active')
  })
  return () => sub.remove()
})
