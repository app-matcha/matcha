import { Injectable, NotFoundException } from '@nestjs/common';
import { DrizzleService } from '../../database/drizzle.service';
import { SupabaseService } from '../../auth/supabase.service';
import { userProfiles, UserProfile, NewUserProfile } from '../../database/schema';
import { eq, like, desc, ilike } from 'drizzle-orm';
import { CreateUserProfileDto, UpdateUserProfileDto } from './users.dto';

@Injectable()
export class UsersService {
  constructor(
    private drizzle: DrizzleService,
    private supabaseService: SupabaseService,
  ) {}

  async createUserProfile(supabaseId: string, data: CreateUserProfileDto): Promise<UserProfile> {
    const [userProfile] = await this.drizzle.db
      .insert(userProfiles)
      .values({
        supabaseId,
        ...data,
      })
      .returning();
    return userProfile;
  }

  async findUserProfileBySupabaseId(supabaseId: string): Promise<UserProfile | null> {
    const [userProfile] = await this.drizzle.db
      .select()
      .from(userProfiles)
      .where(eq(userProfiles.supabaseId, supabaseId))
      .limit(1);
    return userProfile || null;
  }

  async findUserProfileById(id: string): Promise<UserProfile | null> {
    const [userProfile] = await this.drizzle.db
      .select()
      .from(userProfiles)
      .where(eq(userProfiles.id, id))
      .limit(1);
    return userProfile || null;
  }

  async updateUserProfile(supabaseId: string, data: UpdateUserProfileDto): Promise<UserProfile> {
    const [userProfile] = await this.drizzle.db
      .update(userProfiles)
      .set({
        ...data,
        updatedAt: new Date(),
      })
      .where(eq(userProfiles.supabaseId, supabaseId))
      .returning();
    return userProfile;
  }

  async deleteUserProfile(supabaseId: string): Promise<UserProfile> {
    const [userProfile] = await this.drizzle.db
      .delete(userProfiles)
      .where(eq(userProfiles.supabaseId, supabaseId))
      .returning();
    return userProfile;
  }

  async searchUserProfilesByName(userName: string): Promise<UserProfile[]> {
    return this.drizzle.db
      .select()
      .from(userProfiles)
      .where(ilike(userProfiles.userName, `%${userName}%`))
      .orderBy(desc(userProfiles.createdAt));
  }

  async findAllUserProfiles(): Promise<UserProfile[]> {
    return this.drizzle.db
      .select()
      .from(userProfiles)
      .orderBy(desc(userProfiles.createdAt));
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
