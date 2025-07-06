// Common types for the application
export interface User {
  id: string
  email: string
  name?: string
  avatar_url?: string
}

export interface Restaurant {
  id: string
  name: string
  description?: string
  address: string
  latitude: number
  longitude: number
  rating?: number
  image_url?: string
}

export interface AuthSession {
  user: User
  access_token: string
  refresh_token: string
}
