import 'reflect-metadata';
import { ValidationPipe } from '@nestjs/common';
import { NestFactory } from '@nestjs/core';
import { AppModule } from './app.module';

async function bootstrap() {
  const app = await NestFactory.create(AppModule);
  // Valida y transforma los cuerpos JSON con los DTO; rechaza campos de más
  // (por ejemplo, alguien intentando mandar fotos o notas: RN-12).
  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      forbidNonWhitelisted: true,
      transform: true,
    }),
  );
  const puerto = Number(process.env.PUERTO ?? 3000);
  // 0.0.0.0 para que el emulador (10.0.2.2) o un teléfono en la misma red lo alcancen.
  await app.listen(puerto, '0.0.0.0');
  console.log(`Bitácora API escuchando en http://0.0.0.0:${puerto}`);
}
bootstrap();
