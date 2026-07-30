import { Module } from '@nestjs/common';
import { ConfigModule, ConfigService } from '@nestjs/config';
import { TypeOrmModule } from '@nestjs/typeorm';
import { ThrottlerModule } from '@nestjs/throttler';
import { EventEmitterModule } from '@nestjs/event-emitter';
import { ScheduleModule } from '@nestjs/schedule';
import appConfig from './config/app.config';
import databaseConfig from './config/database.config';
import { RedisModule } from './common/redis/redis.module';
import { AuthModule } from './modules/auth/auth.module';
import { TransactionsModule } from './modules/transactions/transactions.module';
import { AccountsModule } from './modules/accounts/accounts.module';
import { CategoriesModule } from './modules/categories/categories.module';
import { BudgetsModule } from './modules/budgets/budgets.module';
import { GoalsModule } from './modules/goals/goals.module';
import { AiModule } from './modules/ai/ai.module';

// Entities
import { UserEntity } from './database/entities/user.entity';
import { AccountEntity } from './database/entities/account.entity';
import { CategoryEntity } from './database/entities/category.entity';
import { TransactionEntity } from './database/entities/transaction.entity';
import { BudgetEntity } from './database/entities/budget.entity';
import { GoalEntity } from './database/entities/goal.entity';

@Module({
  imports: [
    // Config global
    ConfigModule.forRoot({
      isGlobal: true,
      load: [appConfig, databaseConfig],
      envFilePath: ['.env'],
    }),

    // Base de datos
    TypeOrmModule.forRootAsync({
      inject: [ConfigService],
      useFactory: (config: ConfigService) => ({
        type: 'postgres',
        host: config.get<string>('DB_HOST') || 'localhost',
        port: config.get<number>('DB_PORT') || 5432,
        username: config.get<string>('DB_USER') || 'finia',
        password: String(config.get('DB_PASSWORD') || 'finia_secret'),
        database: config.get<string>('DB_NAME') || 'finia_db',
        entities: [
          UserEntity,
          AccountEntity,
          CategoryEntity,
          TransactionEntity,
          BudgetEntity,
          GoalEntity,
        ],
        synchronize: true,
        logging: false,
      }),
    }),

    // Rate limiting
    ThrottlerModule.forRoot([{ name: 'default', ttl: 60000, limit: 100 }]),

    // Eventos y scheduler
    EventEmitterModule.forRoot(),
    ScheduleModule.forRoot(),

    // Módulos propios
    RedisModule,
    AuthModule,
    TransactionsModule,
    AccountsModule,
    CategoriesModule,
    BudgetsModule,
    GoalsModule,
    AiModule,
  ],
})
export class AppModule {}
