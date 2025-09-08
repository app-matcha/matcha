CREATE TABLE "user_profiles" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"supabase_id" varchar(255) NOT NULL,
	"user_name" varchar(255),
	"phone" varchar(255),
	"preferences" json,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL,
	CONSTRAINT "user_profiles_supabase_id_unique" UNIQUE("supabase_id")
);
