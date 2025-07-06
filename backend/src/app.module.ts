import { Data } from './../../frontend/node_modules/metro/src/Server/MultipartResponse.d';
import { Module } from '@nestjs/common';
import { UsersModule } from './modules/users/users.module';
import { AuthModule } from './auth/auth.module';
import { DatasetPopulateModule } from './database_populate/dataset-populate.module';
import { PrismaModule } from './database/prisma.module';

@Module({
  imports: [AuthModule, UsersModule, DatasetPopulateModule, PrismaModule],
  controllers: [],
  providers: [],
})
export class AppModule {}
