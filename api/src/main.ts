import 'reflect-metadata';
import { ValidationPipe } from '@nestjs/common';
import { NestFactory } from '@nestjs/core';
import { AppModule } from './app.module';

async function bootstrap() {
  const app = await NestFactory.create(AppModule);
  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      forbidNonWhitelisted: true,
      transform: true,
    }),
  );
  const puerto = Number(process.env.PUERTO ?? 3000);
  await app.listen(puerto, '0.0.0.0');
  console.log(`Bitácora API escuchando en http://0.0.0.0:${puerto}`);
}
bootstrap();
