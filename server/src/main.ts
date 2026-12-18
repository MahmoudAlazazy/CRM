import 'dotenv/config';
import { Logger } from '@nestjs/common';
import { NestFactory } from '@nestjs/core';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
import { AppModule } from './app.module';
import { configureApp } from './app.setup';
import { assertEnvironment, env } from './config/env';

async function bootstrap(): Promise<void> {
  assertEnvironment();

  const app = await NestFactory.create(AppModule, { bufferLogs: true });
  configureApp(app);

  const swaggerConfig = new DocumentBuilder()
    .setTitle('Sakna CRM API')
    .setDescription(
      'عقد واجهة البرمجة كما في docs/API_DOCUMENTATION.md: غلاف واحد للردود، الشركة من التوكن، وصلاحية على كل مسار.',
    )
    .setVersion('1.0.0')
    .addBearerAuth({ type: 'http', scheme: 'bearer', bearerFormat: 'JWT' })
    .build();
  SwaggerModule.setup('api/docs', app, SwaggerModule.createDocument(app, swaggerConfig));

  await app.listen(env.port);
  Logger.log(`Sakna CRM API on http://localhost:${env.port}/api/v1`, 'Bootstrap');
  Logger.log(`Swagger on http://localhost:${env.port}/api/docs`, 'Bootstrap');
}

void bootstrap();
