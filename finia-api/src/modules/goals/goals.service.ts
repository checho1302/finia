import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { GoalEntity } from '../../database/entities/goal.entity';
import { CreateGoalDto } from './dto/create-goal.dto';

@Injectable()
export class GoalsService {
  constructor(
    @InjectRepository(GoalEntity)
    private readonly repo: Repository<GoalEntity>,
  ) {}

  async create(userId: string, dto: CreateGoalDto) {
    const goal = this.repo.create({
      userId,
      name: dto.name,
      description: dto.description,
      targetAmount: dto.targetAmount,
      currentAmount: dto.currentAmount ?? 0,
      currency: dto.currency ?? 'COP',
      targetDate: dto.targetDate,
      icon: dto.icon,
      color: dto.color,
    });
    return this.repo.save(goal);
  }

  async findAll(userId: string) {
    return this.repo.find({
      where: { userId },
      order: { createdAt: 'DESC' },
    });
  }

  async findOne(userId: string, id: string) {
    const goal = await this.repo.findOne({ where: { id, userId } });
    if (!goal) throw new NotFoundException('Meta no encontrada');
    return goal;
  }

  async addFunds(userId: string, id: string, amount: number) {
    const goal = await this.findOne(userId, id);
    goal.currentAmount = +goal.currentAmount + amount;
    if (+goal.currentAmount >= +goal.targetAmount) {
      goal.status = 'completed';
    }
    return this.repo.save(goal);
  }

  async update(userId: string, id: string, dto: Partial<CreateGoalDto>) {
    const goal = await this.findOne(userId, id);
    Object.assign(goal, dto);
    return this.repo.save(goal);
  }

  async remove(userId: string, id: string) {
    const goal = await this.findOne(userId, id);
    await this.repo.remove(goal);
  }
}
