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
// this, refetch-on-foreground never fires. Web already has a working listener, so
// the guard has to be on the registration: replacing it and then no-opping inside
// the handler would turn refetch-on-focus off there.
if (Platform.OS !== 'web') {
  focusManager.setEventListener((handleFocus) => {
    const sub = AppState.addEventListener('change', (status: AppStateStatus) => {
      handleFocus(status === 'active')
    })
    return () => sub.remove()
  })
}
