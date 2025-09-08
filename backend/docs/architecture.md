# Architecture

## System Overview

```
Frontend → Backend (NestJS) → Supabase Auth
                ↓
         PostgreSQL (App Data)
```

## Key Components

### Authentication
- **Supabase**: Handles user auth and JWT tokens
- **Custom JWT Strategy**: Validates Supabase tokens
- **No local auth**: All authentication via Supabase

### Database
- **Supabase**: User authentication data
- **PostgreSQL**: App-specific user profiles
- **Prisma**: ORM for database operations

### User Management
- **Hybrid approach**: Supabase for auth, local DB for profiles
- **Auto-creation**: Profiles created on first API call
- **Single source of truth**: Supabase user ID links everything

## Data Flow

1. **User authenticates** with Supabase
2. **Frontend gets** JWT token
3. **API calls include** token in Authorization header
4. **Backend validates** token with Supabase
5. **Profile auto-created** if doesn't exist
6. **Response combines** Supabase + profile data

## Benefits

- ✅ **Simplified auth** - No local user management
- ✅ **Secure** - Leverages Supabase security
- ✅ **Scalable** - Stateless backend design
- ✅ **Fast development** - Focus on business logic
