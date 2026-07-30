import { NestFactory } from '@nestjs/core';
import { ValidationPipe, Logger } from '@nestjs/common';
import { SwaggerModule, DocumentBuilder } from '@nestjs/swagger';
import { ConfigService } from '@nestjs/config';
import helmet from 'helmet';
import { AppModule } from './app.module';
import { HttpExceptionFilter } from './common/filters/http-exception.filter';
import { TransformInterceptor } from './common/interceptors/transform.interceptor';
import { CategoriesService } from './modules/categories/categories.service';

async function bootstrap() {
  const logger = new Logger('Finia API');
  const app = await NestFactory.create(AppModule);
  const config = app.get(ConfigService);
  const port = config.get<number>('PORT', 3000);

  // Seguridad
  app.use(helmet({ contentSecurityPolicy: false }));

  // CORS
  app.enableCors({ origin: '*', credentials: true });

  // Prefijo global
  app.setGlobalPrefix('api/v1');

  // Validación
  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      forbidNonWhitelisted: true,
      transform: true,
      transformOptions: { enableImplicitConversion: true },
    }),
  );

  // Filtros e interceptores
  app.useGlobalFilters(new HttpExceptionFilter());
  app.useGlobalInterceptors(new TransformInterceptor());

  // Swagger
  const swagger = new DocumentBuilder()
    .setTitle('Finia API')
    .setDescription('Gestor financiero con IA para Latinoamérica')
    .setVersion('1.0')
    .addBearerAuth()
    .addTag('auth', 'Autenticación')
    .build();

  SwaggerModule.setup('docs', app, SwaggerModule.createDocument(app, swagger), {
    swaggerOptions: { persistAuthorization: true },
  });

  // Seed categorías del sistema al arrancar
  const categoriesService = app.get(CategoriesService);
  await categoriesService.seedSystemCategories();

  await app.listen(port);
  logger.log(`🚀 API corriendo en http://localhost:${port}`);
  logger.log(`📚 Swagger en http://localhost:${port}/docs`);
}

bootstrap();
