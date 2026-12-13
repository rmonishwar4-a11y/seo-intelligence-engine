import 'reflect-metadata';
import { Logger } from '@nestjs/common';

async function bootstrap(): Promise<void> {
  Logger.log('SEO Intelligence worker runtime initialized', 'WorkerBootstrap');
}

void bootstrap();
