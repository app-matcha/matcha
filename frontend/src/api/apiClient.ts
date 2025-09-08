import { API_BASE_URL } from '../constants/index'
import { supabase } from './supabase'
import AsyncStorage from '@react-native-async-storage/async-storage'

class ApiClient {
  private baseUrl: string

  constructor(baseUrl: string = API_BASE_URL) {
    this.baseUrl = baseUrl
  }

  private async getAuthToken(): Promise<string | null> {
    try {
      // Get the current session from Supabase
      const { data: { session } } = await supabase.auth.getSession()
      return session?.access_token || null
    } catch (error) {
      console.error('Failed to get auth token:', error)
      return null
    }
  }

  private async makeRequest(endpoint: string, options: RequestInit = {}): Promise<any> {
    const token = await this.getAuthToken()
    
    const defaultHeaders: HeadersInit = {
      'Content-Type': 'application/json',
    }

    if (token) {
      defaultHeaders['Authorization'] = `Bearer ${token}`
    }

    const config: RequestInit = {
      ...options,
      headers: {
        ...defaultHeaders,
        ...options.headers,
      },
    }

    try {
      const response = await fetch(`${this.baseUrl}${endpoint}`, config)
      
      if (!response.ok) {
        throw new Error(`HTTP error! status: ${response.status}`)
      }

      const contentType = response.headers.get('content-type')
      if (contentType && contentType.includes('application/json')) {
        return await response.json()
      }
      
      return await response.text()
    } catch (error) {
      console.error('API request failed:', error)
      throw error
    }
  }

  // Sync with Supabase - this method can be used to sync user data with your backend
  async syncWithSupabase(): Promise<any> {
    try {
      // Get the current session from Supabase
      const { data: { session } } = await supabase.auth.getSession()
      
      if (!session) {
        throw new Error('No active session found')
      }
      
      // You can implement additional sync logic here
      // For example, creating or updating user profile in your backend
      return { success: true, session }
    } catch (error) {
      console.error('Failed to sync with Supabase:', error)
      throw error
    }
  }

  // User profile methods
  async getUserProfile(): Promise<any> {
    return this.makeRequest('/users/profile')
  }

  async updateUserProfile(userData: any): Promise<any> {
    return this.makeRequest('/users/profile', {
      method: 'PUT',
      body: JSON.stringify(userData),
    })
  }

  // Generic CRUD methods
  async get(endpoint: string): Promise<any> {
    return this.makeRequest(endpoint)
  }

  async post(endpoint: string, data: any): Promise<any> {
    return this.makeRequest(endpoint, {
      method: 'POST',
      body: JSON.stringify(data),
    })
  }

  async put(endpoint: string, data: any): Promise<any> {
    return this.makeRequest(endpoint, {
      method: 'PUT',
      body: JSON.stringify(data),
    })
  }

  async delete(endpoint: string): Promise<any> {
    return this.makeRequest(endpoint, {
      method: 'DELETE',
    })
  }
}

export const apiClient = new ApiClient()
