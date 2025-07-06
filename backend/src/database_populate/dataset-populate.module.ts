import { Module } from '@nestjs/common';
import { DatasetPopulateService } from './dataset-populate.service';
import { TripadvisorApiService } from './tripadvisor-api.service';
import { HttpModule } from '@nestjs/axios';
import { PrismaService } from '../database/prisma.service';

@Module({
  imports: [HttpModule],
  providers: [DatasetPopulateService, TripadvisorApiService, PrismaService],
  exports: [DatasetPopulateService, PrismaService], // Export if other modules need it
})
export class DatasetPopulateModule {}