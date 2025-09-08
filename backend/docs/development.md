# Development

## Setup

```bash
# Clone and install
git clone <repo>
cd matcha/backend
npm install

# Environment
cp example.env .env
# Edit .env with your values

# Database
npx prisma generate
npx prisma migrate dev

# Start development
npm run start:dev
```

## Project Structure

```
src/
├── auth/           # Authentication
├── modules/users/  # User management
├── database/       # Database module
└── main.ts         # Entry point
```

## Development Workflow

### Adding Features
```bash
# Generate new module
nest generate module modules/feature-name
nest generate controller modules/feature-name
nest generate service modules/feature-name
```

### Database Changes
```bash
# Edit schema.prisma
npx prisma migrate dev --name description
npx prisma generate
```

### Code Quality
```bash
npm run lint        # Check code
npm run format      # Format code
npm run build       # Type check
```

## Coding Standards

### TypeScript
- Use explicit types, avoid `any`
- Proper error handling with try/catch
- DTO validation with decorators

### NestJS
- Clear module organization
- Constructor dependency injection
- Swagger documentation

### Database
- Clear model definitions
- Proper indexing
- Migration strategy

## API Development

### Controllers
```typescript
@Controller('users')
export class UsersController {
  @Get('profile')
  @UseGuards(AuthGuard('jwt'))
  async getProfile(@Request() req) {
    // Implementation
  }
}
```

### Services
```typescript
@Injectable()
export class UsersService {
  constructor(private prisma: PrismaService) {}

  async createUser(data: CreateUserDto) {
    return this.prisma.userProfile.create({ data });
  }
}
```

## Debugging

### Development Tools
- VS Code with NestJS extensions
- Prisma Studio for database
- Postman for API testing

### Common Issues
- **Database**: Check connection and migrations
- **Auth**: Verify Supabase configuration
- **API**: Check route registration and validation

## Testing

```bash
npm run test        # Unit tests
npm run test:e2e    # End-to-end tests
npm run test:cov    # Coverage
```

## Deployment

```bash
npm run build       # Production build
npm run start:prod  # Production start
```

## Resources

- [NestJS Docs](https://docs.nestjs.com/)
- [Prisma Docs](https://www.prisma.io/docs/)
- [Supabase Docs](https://supabase.com/docs)
