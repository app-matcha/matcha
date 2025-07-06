import { NestFactory } from '@nestjs/core';
import { AppModule } from '../app.module';
import { DatasetPopulateService } from '../database_populate/dataset-populate.service';

async function bootstrap() {
  const app = await NestFactory.createApplicationContext(AppModule);
  const populateService = app.get(DatasetPopulateService);

  // Test with a small area
  await populateService.populate(38.7, 38.72, -9.15, -9.13, 1);
  
  await app.close();
}

bootstrap();