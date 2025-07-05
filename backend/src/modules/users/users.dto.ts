import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsEmail, IsString, IsOptional, IsNotEmpty } from 'class-validator';

export class CreateUserDto {
  @ApiProperty({
    description: 'User email address',
    example: 'john.doe@example.com',
    type: String,
  })
  @IsEmail({}, { message: 'Please provide a valid email address' })
  @IsNotEmpty({ message: 'Email is required' })
  email: string;

  @ApiPropertyOptional({
    description: 'User full name',
    example: 'John Doe',
    type: String,
  })
  @IsString({ message: 'Name must be a string' })
  @IsOptional()
  name?: string;
}

export class UpdateUserDto {
  @ApiPropertyOptional({
    description: 'User email address',
    example: 'john.doe@example.com',
    type: String,
  })
  @IsEmail({}, { message: 'Please provide a valid email address' })
  @IsOptional()
  email?: string;

  @ApiPropertyOptional({
    description: 'User full name',
    example: 'John Doe',
    type: String,
  })
  @IsString({ message: 'Name must be a string' })
  @IsOptional()
  name?: string;
}

export class UserResponseDto {
  @ApiProperty({
    description: 'Unique user identifier',
    example: 1,
    type: Number,
  })
  id: number;

  @ApiProperty({
    description: 'User email address',
    example: 'john.doe@example.com',
    type: String,
  })
  email: string;

  @ApiProperty({
    description: 'User full name',
    example: 'John Doe',
    type: String,
    nullable: true,
  })
  name: string | null;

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
