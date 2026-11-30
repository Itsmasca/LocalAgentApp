import { Module } from '@nestjs/common';
import { DbModule } from './db/db.module';
import { ReportesModule } from './reportes/reportes.module';
import { SaludController } from './salud/salud.controller';

@Module({
  imports: [DbModule, ReportesModule],
  controllers: [SaludController],
})
export class AppModule {}
