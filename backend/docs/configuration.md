# Configuration

## Environment Variables

Create `.env` file in backend root:

```env
# Database
DATABASE_URL="postgresql://postgres:[PASSWORD]@aws-0-eu-west-3.pooler.supabase.com:5432/postgres"

# Supabase
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-anon-key

# JWT (legacy)
JWT_SECRET="supabase-secret-jwt"
```

## Supabase Setup

1. **Create project** at [supabase.com](https://supabase.com)
2. **Get credentials** from Settings → API
3. **Enable auth** in Authentication → Settings

## Database Setup

```bash
# Generate Prisma client
npx prisma generate

# Run migrations
npx prisma migrate dev

# View database
npx prisma studio
```

## Development

```bash
# Install dependencies
npm install

# Start development server
npm run start:dev

# Build for production
npm run build
```

## Production

```env
NODE_ENV=production
PORT=3000
# ... other production variables
```

## Troubleshooting

- **Database issues**: Check DATABASE_URL format
- **Supabase issues**: Verify URL and API key
- **Environment issues**: Restart after changing .env
