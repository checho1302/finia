import { Injectable, NotFoundException, Logger } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { AccountEntity } from '../../database/entities/account.entity';
import { CreateAccountDto } from './dto/create-account.dto';

@Injectable()
export class AccountsService {
  private readonly logger = new Logger(AccountsService.name);

  constructor(
    @InjectRepository(AccountEntity)
    private readonly repo: Repository<AccountEntity>,
  ) {}

  async create(userId: string, dto: CreateAccountDto) {
    const account = this.repo.create({
      userId,
      name: dto.name,
      type: dto.type,
      currency: dto.currency,
      balance: dto.initialBalance ?? 0,
      color: dto.color ?? '#6366F1',
      icon: dto.icon ?? 'account_balance',
    });
    const saved = await this.repo.save(account);
    this.logger.log(`Cuenta creada: ${saved.id}`);
    return saved;
  }

  async findAll(userId: string) {
    return this.repo.find({
      where: { userId, isActive: true },
      order: { createdAt: 'ASC' },
    });
  }

  async findOne(userId: string, id: string) {
    const account = await this.repo.findOne({
      where: { id, userId, isActive: true },
    });
    if (!account) throw new NotFoundException('Cuenta no encontrada');
    return account;
  }

  async update(userId: string, id: string, dto: Partial<CreateAccountDto>) {
    const account = await this.findOne(userId, id);
    if (dto.name) account.name = dto.name;
    if (dto.color) account.color = dto.color;
    if (dto.icon) account.icon = dto.icon;
    return this.repo.save(account);
  }

  async remove(userId: string, id: string) {
    const account = await this.findOne(userId, id);
    account.isActive = false;
    await this.repo.save(account);
  }

  async getTotalBalance(userId: string) {
    const result = await this.repo
      .createQueryBuilder('a')
      .select('SUM(a.balance)', 'total')
      .addSelect('a.currency', 'currency')
      .where('a.user_id = :userId', { userId })
      .andWhere('a.is_active = true')
      .andWhere('a.include_in_total = true')
      .groupBy('a.currency')
      .getRawMany();
    return result;
  }
}
