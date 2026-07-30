import { Injectable, NotFoundException, Logger } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { BudgetEntity } from '../../database/entities/budget.entity';
import { CreateBudgetDto } from './dto/create-budget.dto';

@Injectable()
export class BudgetsService {
  private readonly logger = new Logger(BudgetsService.name);

  constructor(
    @InjectRepository(BudgetEntity)
    private readonly repo: Repository<BudgetEntity>,
  ) {}

  async create(userId: string, dto: CreateBudgetDto) {
    const budget = this.repo.create({
      userId,
      name: dto.name,
      amount: dto.amount,
      period: dto.period,
      categoryId: dto.categoryId,
      startDate: dto.startDate,
      endDate: dto.endDate,
      alertThreshold: dto.alertThreshold ?? 80,
      spentAmount: 0,
    });
    const saved = await this.repo.save(budget);
    this.logger.log(`Presupuesto creado: ${saved.id}`);
    return saved;
  }

  async findAll(userId: string) {
    return this.repo.find({
      where: { userId, isActive: true },
      relations: { category: true },
      order: { createdAt: 'DESC' },
    });
  }

  async findOne(userId: string, id: string) {
    const budget = await this.repo.findOne({
      where: { id, userId },
      relations: { category: true },
    });
    if (!budget) throw new NotFoundException('Presupuesto no encontrado');
    return budget;
  }

  async update(userId: string, id: string, dto: Partial<CreateBudgetDto>) {
    const budget = await this.findOne(userId, id);
    if (dto.name) budget.name = dto.name;
    if (dto.amount) budget.amount = dto.amount;
    if (dto.alertThreshold) budget.alertThreshold = dto.alertThreshold;
    if (dto.endDate) budget.endDate = dto.endDate;
    return this.repo.save(budget);
  }

  async remove(userId: string, id: string) {
    const budget = await this.findOne(userId, id);
    budget.isActive = false;
    await this.repo.save(budget);
  }

  async getSummary(userId: string) {
    const budgets = await this.findAll(userId);
    return budgets.map((b) => ({
      ...b,
      percentUsed:
        b.amount > 0 ? Math.round((b.spentAmount / b.amount) * 100) : 0,
      remaining: b.amount - b.spentAmount,
      isOverBudget: b.spentAmount > b.amount,
      isNearLimit: b.spentAmount / b.amount >= b.alertThreshold / 100,
    }));
  }
}
