import { Injectable, OnModuleDestroy, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import Redis from 'ioredis';

@Injectable()
export class RedisService implements OnModuleDestroy {
  private readonly logger = new Logger(RedisService.name);
  readonly client: Redis;

  constructor(private readonly config: ConfigService) {
    this.client = new Redis({
      host: config.get('REDIS_HOST', 'localhost'),
      port: config.get<number>('REDIS_PORT', 6379),
      password: config.get('REDIS_PASSWORD') || undefined,
      lazyConnect: true,
      retryStrategy: (times) => Math.min(times * 100, 3000),
    });

    this.client.on('connect', () => this.logger.log('✅ Redis conectado'));
    this.client.on('error', (e) => this.logger.error('Redis error', e.message));
    this.client.connect().catch(() => {});
  }

  async get(key: string) {
    return this.client.get(key);
  }
  async set(key: string, value: string) {
    await this.client.set(key, value);
  }
  async setex(key: string, ttl: number, value: string) {
    await this.client.setex(key, ttl, value);
  }
  async del(key: string) {
    await this.client.del(key);
  }
  async exists(key: string) {
    return this.client.exists(key);
  }

  onModuleDestroy() {
    this.client.disconnect();
  }
}
