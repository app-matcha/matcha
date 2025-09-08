import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsString, IsOptional, IsObject } from 'class-validator';
import { UserProfile } from '../../../generated/prisma/client.js';

export class CreateUserProfileDto {
  @ApiPropertyOptional({
    description: 'User display name',
    example: 'John Doe',
    type: String,
  })
  @IsString({ message: 'User name must be a string' })
  @IsOptional()
  userName?: string;

  @ApiPropertyOptional({
    description: 'User phone number',
    example: '+1234567890',
    type: String,
  })
  @IsString({ message: 'Phone must be a string' })
  @IsOptional()
  phone?: string;

  @ApiPropertyOptional({
    description: 'User preferences (JSON object)',
    example: { theme: 'dark', notifications: true },
    type: Object,
  })
  @IsObject({ message: 'Preferences must be an object' })
  @IsOptional()
  preferences?: UserProfile;
}

export class UpdateUserProfileDto {
  @ApiPropertyOptional({
    description: 'User display name',
    example: 'John Doe',
    type: String,
  })
  @IsString({ message: 'User name must be a string' })
  @IsOptional()
  userName?: string;

  @ApiPropertyOptional({
    description: 'User phone number',
    example: '+1234567890',
    type: String,
  })
  @IsString({ message: 'Phone must be a string' })
  @IsOptional()
  phone?: string;

  @ApiPropertyOptional({
    description: 'User preferences (JSON object)',
    example: { theme: 'dark', notifications: true },
    type: Object,
  })
  @IsObject({ message: 'Preferences must be an object' })
  @IsOptional()
  preferences: UserProfile;
}

export class UserResponseDto {
  @ApiProperty({
    description: 'Supabase user ID',
    example: '123e4567-e89b-12d3-a456-426614174000',
    type: String,
  })
  id: string;

  @ApiProperty({
    description: 'User email address (from Supabase)',
    example: 'john.doe@example.com',
    type: String,
  })
  email: string;

  @ApiPropertyOptional({
    description: 'User display name',
    example: 'John Doe',
    type: String,
    nullable: true,
  })
  userName: string | null;

  @ApiPropertyOptional({
    description: 'User phone number',
    example: '+1234567890',
    type: String,
    nullable: true,
  })
  phone: string | null;

  @ApiPropertyOptional({
    description: 'User preferences',
    example: { theme: 'dark', notifications: true },
    type: Object,
    nullable: true,
  })
  preferences: UserProfile;

  @ApiProperty({
    description: 'User creation timestamp',
    example: '2025-07-05T22:00:00.000Z',
    type: Date,
  })
  createdAt: Date;

  @ApiProperty({
    description: 'User last update timestamp',
    example: '2025-07-05T22:00:00.000Z',
    type: Date,
  })
  updatedAt: Date;
}
