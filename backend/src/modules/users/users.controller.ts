import {
  Controller,
  Get,
  Post,
  Put,
  Delete,
  Body,
  Param,
  Query,
  HttpException,
  HttpStatus,
  ValidationPipe,
  UsePipes,
  UseGuards,
  Request,
  ParseUUIDPipe,
} from '@nestjs/common';
import {
  ApiTags,
  ApiOperation,
  ApiResponse,
  ApiParam,
  ApiQuery,
  ApiBody,
  ApiBadRequestResponse,
  ApiNotFoundResponse,
  ApiConflictResponse,
  ApiInternalServerErrorResponse,
  ApiBearerAuth,
  ApiUnauthorizedResponse,
} from '@nestjs/swagger';
import { AuthGuard } from '@nestjs/passport';
import { UsersService } from './users.service';
import { CreateUserProfileDto, UpdateUserProfileDto, UserResponseDto } from './users.dto';
import { UserProfile } from '../../../generated/prisma/client.js';

@ApiTags('Users')
@Controller('users')
@UsePipes(new ValidationPipe({ whitelist: true, forbidNonWhitelisted: true }))
export class UsersController {
  constructor(private readonly usersService: UsersService) {}

  @UseGuards(AuthGuard('jwt'))
  @Get('profile')
  @ApiBearerAuth('jwt')
  @ApiOperation({ summary: 'Get current user profile' })
  @ApiResponse({ status: 200, type: UserResponseDto })
  @ApiUnauthorizedResponse({ description: 'Invalid or missing JWT token' })
  async getProfile(@Request() req): Promise<UserResponseDto> {
    try {
      const { profile, supabaseUser } = await this.usersService.getOrCreateUserProfile(
        req.user.userId,
        req.user.email,
        req.user.supabaseUser
      );
      return this.mapToResponseDto(profile, supabaseUser);
    } catch (error) {
      throw new HttpException('Failed to fetch user profile', HttpStatus.INTERNAL_SERVER_ERROR);
    }
  }

  @UseGuards(AuthGuard('jwt'))
  @Put('profile')
  @ApiBearerAuth('jwt')
  @ApiOperation({ summary: 'Update current user profile' })
  @ApiBody({ type: UpdateUserProfileDto })
  @ApiResponse({ status: 200, type: UserResponseDto })
  @ApiUnauthorizedResponse({ description: 'Invalid or missing JWT token' })
  async updateProfile(
    @Request() req,
    @Body() updateUserProfileDto: UpdateUserProfileDto,
  ): Promise<UserResponseDto> {
    try {
      const profile = await this.usersService.updateUserProfile(
        req.user.userId,
        updateUserProfileDto
      );
      
      // Get fresh Supabase user data
      const { supabaseUser } = await this.usersService.getOrCreateUserProfile(
        req.user.userId,
        req.user.email,
        req.user.supabaseUser
      );
      
      return this.mapToResponseDto(profile, supabaseUser);
    } catch (error) {
      throw new HttpException('Failed to update user profile', HttpStatus.INTERNAL_SERVER_ERROR);
    }
  }

  @Get('profiles')
  @ApiOperation({ summary: 'Get all user profiles' })
  @ApiQuery({ name: 'search', required: false, description: 'Search by name' })
  @ApiResponse({ status: 200, type: [UserResponseDto] })
  async findAllUserProfiles(@Query('search') search?: string): Promise<UserResponseDto[]> {
    try {
      const profiles = search 
        ? await this.usersService.searchUserProfilesByName(search)
        : await this.usersService.findAllUserProfiles();
      
      // For now, return profiles without Supabase user data
      // In a real app, you might want to fetch Supabase data for each profile
      return profiles.map(profile => this.mapToResponseDto(profile, null));
    } catch (error) {
      throw new HttpException('Failed to fetch user profiles', HttpStatus.INTERNAL_SERVER_ERROR);
    }
  }

  @Get('profiles/:id')
  @ApiOperation({ summary: 'Get user profile by ID' })
  @ApiParam({ name: 'id', description: 'Profile UUID' })
  @ApiResponse({ status: 200, type: UserResponseDto })
  @ApiNotFoundResponse({ description: 'User profile not found' })
  async findUserProfileById(@Param('id', ParseUUIDPipe) id: string): Promise<UserResponseDto> {
    try {
      const profile = await this.usersService.findUserProfileById(id);
      if (!profile) {
        throw new HttpException('User profile not found', HttpStatus.NOT_FOUND);
      }
      return this.mapToResponseDto(profile, null);
    } catch (error) {
      if (error instanceof HttpException) {
        throw error;
      }
      throw new HttpException('Failed to fetch user profile', HttpStatus.INTERNAL_SERVER_ERROR);
    }
  }

  @UseGuards(AuthGuard('jwt'))
  @Delete('profile')
  @ApiBearerAuth('jwt')
  @ApiOperation({ summary: 'Delete current user profile' })
  @ApiResponse({ status: 200, schema: { example: { message: 'User profile deleted successfully' } } })
  @ApiUnauthorizedResponse({ description: 'Invalid or missing JWT token' })
  async deleteProfile(@Request() req): Promise<{ message: string }> {
    try {
      await this.usersService.deleteUserProfile(req.user.userId);
      return { message: 'User profile deleted successfully' };
    } catch (error) {
      throw new HttpException('Failed to delete user profile', HttpStatus.INTERNAL_SERVER_ERROR);
    }
  }

  private mapToResponseDto(profile: UserProfile, supabaseUser: any): UserResponseDto {
    return {
      id: supabaseUser?.id || profile.supabaseId,
      email: supabaseUser?.email || '',
      userName: profile.userName,
      phone: profile.phone,
      preferences: profile.preferences,
      createdAt: profile.createdAt,
      updatedAt: profile.updatedAt,
    };
  }
}