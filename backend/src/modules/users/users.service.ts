import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../../database/prisma.service';
import { SupabaseService } from '../../auth/supabase.service';
import { UserProfile, Prisma } from '../../../generated/prisma/client.js';
import { CreateUserProfileDto, UpdateUserProfileDto } from './users.dto';

@Injectable()
export class UsersService {
  constructor(
    private prisma: PrismaService,
    private supabaseService: SupabaseService,
  ) {}

  async createUserProfile(supabaseId: string, data: CreateUserProfileDto): Promise<UserProfile> {
    return this.prisma.userProfile.create({
      data: {
        supabaseId,
        ...data,
      },
    });
  }

  async findUserProfileBySupabaseId(supabaseId: string): Promise<UserProfile | null> {
    return this.prisma.userProfile.findUnique({
      where: { supabaseId },
    });
  }

  async findUserProfileById(id: string): Promise<UserProfile | null> {
    return this.prisma.userProfile.findUnique({
      where: { id },
    });
  }

  async updateUserProfile(supabaseId: string, data: UpdateUserProfileDto): Promise<UserProfile> {
    return this.prisma.userProfile.update({
      where: { supabaseId },
      data,
    });
  }

  async deleteUserProfile(supabaseId: string): Promise<UserProfile> {
    return this.prisma.userProfile.delete({
      where: { supabaseId },
    });
  }

  async searchUserProfilesByName(userName: string): Promise<UserProfile[]> {
    return this.prisma.userProfile.findMany({
      where: {
        userName: {
          contains: userName,
          mode: 'insensitive',
        },
      },
      orderBy: {
        createdAt: 'desc',
      },
    });
  }

  async findAllUserProfiles(): Promise<UserProfile[]> {
    return this.prisma.userProfile.findMany({
      orderBy: {
        createdAt: 'desc',
      },
    });
  }

  async getOrCreateUserProfile(supabaseId: string, email: string, supabaseUserData?: any): Promise<{ profile: UserProfile; supabaseUser: any }> {
    // Check if profile exists
    let profile = await this.findUserProfileBySupabaseId(supabaseId);
    
    // Create profile if it doesn't exist
    if (!profile) {
      profile = await this.createUserProfile(supabaseId, {
        userName: supabaseUserData?.user_metadata?.full_name || null,
      });
    }

    // Use provided user data or create a minimal user object
    const supabaseUser = supabaseUserData || {
      id: supabaseId,
      email: email,
      user_metadata: {},
    };

    return { profile, supabaseUser };
  }
}
