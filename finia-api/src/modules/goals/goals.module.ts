import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { GoalEntity } from '../../database/entities/goal.entity';
import { GoalsService } from './goals.service';
import { GoalsController } from './goals.controller';

@Module({
  imports: [TypeOrmModule.forFeature([GoalEntity])],
  providers: [GoalsService],
  controllers: [GoalsController],
})
export class GoalsModule {}
