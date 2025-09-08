import { pgTable, uuid, varchar, text, json, timestamp } from 'drizzle-orm/pg-core';

export const userProfiles = pgTable('user_profiles', {
  id: uuid('id').primaryKey().defaultRandom(),
  supabaseId: varchar('supabaseId', { length: 255 }).notNull().unique(),
  userName: varchar('userName', { length: 255 }),
  phone: varchar('phone', { length: 255 }),
  preferences: json('preferences'),
  createdAt: timestamp('createdAt').defaultNow().notNull(),
  updatedAt: timestamp('updatedAt').defaultNow().notNull(),
});

export type UserProfile = typeof userProfiles.$inferSelect;
export type NewUserProfile = typeof userProfiles.$inferInsert;
