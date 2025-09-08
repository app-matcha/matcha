# Authentication

## Overview

Uses Supabase for authentication with custom JWT strategy for token validation.

## Components

### JWT Strategy
- Validates Supabase JWT tokens
- Extracts user data from tokens
- Protects API routes

### Supabase Service
- Manages Supabase client
- Verifies tokens with Supabase API
- Returns user information

## Authentication Flow

1. **User logs in** via Supabase
2. **Frontend receives** JWT token
3. **API requests include** token in Authorization header
4. **Backend validates** token with Supabase
5. **User data returned** for protected routes

## Protected Routes

```typescript
@UseGuards(AuthGuard('jwt'))
@Get('profile')
async getProfile(@Request() req) {
  // req.user contains: userId, email, role, supabaseUser
}
```

## Environment Variables

```env
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-anon-key
```

## Error Responses

- **401 Unauthorized**: Missing or invalid token
- **Token expired**: Get new token from Supabase
- **Connection issues**: Check Supabase configuration

## Testing

```bash
# Get token
curl -X POST "https://your-project.supabase.co/auth/v1/token?grant_type=password" \
  -H "apikey: [ANON_KEY]" \
  -d '{"email": "user@example.com", "password": "password"}'

# Test endpoint
curl -X GET "http://localhost:3000/users/profile" \
  -H "Authorization: Bearer [TOKEN]"
```
