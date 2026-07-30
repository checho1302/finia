import { Injectable, NotFoundException, Logger } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { EventEmitter2 } from '@nestjs/event-emitter';
import { TransactionEntity } from '../../database/entities/transaction.entity';
import { CreateTransactionDto } from './dto/create-transaction.dto';
import { UpdateTransactionDto } from './dto/update-transaction.dto';
import { FilterTransactionDto } from './dto/filter-transaction.dto';

@Injectable()
export class TransactionsService {
  private readonly logger = new Logger(TransactionsService.name);

  constructor(
    @InjectRepository(TransactionEntity)
    private readonly repo: Repository<TransactionEntity>,
    private readonly events: EventEmitter2,
  ) {}

  async create(userId: string, dto: CreateTransactionDto) {
    const tx = this.repo.create({
      userId,
      accountId: dto.accountId,
      categoryId: dto.categoryId,
      amount: dto.amount,
      currency: dto.currency,
      type: dto.type,
      description: dto.description,
      transactionDate: dto.date ?? new Date().toISOString().split('T')[0],
      paymentMethod: dto.paymentMethod,
      tags: dto.tags ?? [],
      source: dto.source ?? 'manual',
    });

    const saved = await this.repo.save(tx);
    this.events.emit('transaction.created', { userId, transaction: saved });
    this.logger.log(`Transacción creada: ${saved.id}`);
    return saved;
  }

  async findAll(userId: string, filter: FilterTransactionDto) {
    const q = this.repo
      .createQueryBuilder('t')
      .leftJoinAndSelect('t.category', 'category')
      .leftJoinAndSelect('t.account', 'account')
      .where('t.user_id = :userId', { userId })
      .andWhere('t.deleted_at IS NULL')
      .orderBy('t.transaction_date', 'DESC')
      .addOrderBy('t.created_at', 'DESC');

    if (filter.type) q.andWhere('t.type = :type', { type: filter.type });
    if (filter.accountId)
      q.andWhere('t.account_id = :aid', { aid: filter.accountId });
    if (filter.categoryId)
      q.andWhere('t.category_id = :cid', { cid: filter.categoryId });
    if (filter.startDate)
      q.andWhere('t.transaction_date >= :start', { start: filter.startDate });
    if (filter.endDate)
      q.andWhere('t.transaction_date <= :end', { end: filter.endDate });
    if (filter.minAmount)
      q.andWhere('t.amount >= :min', { min: filter.minAmount });
    if (filter.maxAmount)
      q.andWhere('t.amount <= :max', { max: filter.maxAmount });
    if (filter.search) {
      q.andWhere(
        '(t.description ILIKE :s OR t.ai_generated_description ILIKE :s)',
        { s: `%${filter.search}%` },
      );
    }

    const [data, total] = await q
      .skip((filter.page - 1) * filter.limit)
      .take(filter.limit)
      .getManyAndCount();

    return {
      data,
      total,
      page: filter.page,
      lastPage: Math.ceil(total / filter.limit),
    };
  }

  async findOne(userId: string, id: string) {
    const tx = await this.repo.findOne({
      where: { id, userId },
      relations: { category: true, account: true }, // ← objeto, no array
    });
    if (!tx) throw new NotFoundException('Transacción no encontrada');
    return tx;
  }

  async update(userId: string, id: string, dto: UpdateTransactionDto) {
    const tx = await this.findOne(userId, id);

    if (dto.amount !== undefined) tx.amount = dto.amount;
    if (dto.description !== undefined) tx.description = dto.description;
    if (dto.categoryId !== undefined) tx.categoryId = dto.categoryId;
    if (dto.paymentMethod !== undefined) tx.paymentMethod = dto.paymentMethod;
    if (dto.date !== undefined) tx.transactionDate = dto.date;
    if (dto.tags !== undefined) tx.tags = dto.tags;

    const updated = await this.repo.save(tx);
    this.events.emit('transaction.updated', { userId, transaction: updated });
    return updated;
  }

  async remove(userId: string, id: string) {
    const tx = await this.findOne(userId, id);
    await this.repo.softDelete(id);
    this.events.emit('transaction.deleted', { userId, transaction: tx });
  }

  async getSummary(userId: string, month: string) {
    const [year, m] = month.split('-');
    const startDate = `${year}-${m.padStart(2, '0')}-01`;
    const lastDay = new Date(+year, +m, 0).getDate();
    const endDate = `${year}-${m.padStart(2, '0')}-${lastDay}`;

    const totals = await this.repo
      .createQueryBuilder('t')
      .select([
        `COALESCE(SUM(CASE WHEN t.type = 'income'  THEN t.amount ELSE 0 END), 0) AS "totalIncome"`,
        `COALESCE(SUM(CASE WHEN t.type = 'expense' THEN t.amount ELSE 0 END), 0) AS "totalExpense"`,
        `COUNT(*) AS "count"`,
      ])
      .where('t.user_id = :userId', { userId })
      .andWhere('t.transaction_date BETWEEN :start AND :end', {
        start: startDate,
        end: endDate,
      })
      .andWhere('t.deleted_at IS NULL')
      .getRawOne();

    const byCategory = await this.repo
      .createQueryBuilder('t')
      .leftJoin('t.category', 'c')
      .select([
        'c.id          AS "categoryId"',
        'c.name        AS "categoryName"',
        'c.color       AS "categoryColor"',
        'c.icon        AS "categoryIcon"',
        'SUM(t.amount) AS "total"',
        'COUNT(*)      AS "count"',
      ])
      .where('t.user_id = :userId', { userId })
      .andWhere("t.type = 'expense'")
      .andWhere('t.transaction_date BETWEEN :start AND :end', {
        start: startDate,
        end: endDate,
      })
      .andWhere('t.deleted_at IS NULL')
      .groupBy('c.id, c.name, c.color, c.icon')
      .orderBy('"total"', 'DESC')
      .getRawMany();

    const income = parseFloat(totals.totalIncome) || 0;
    const expense = parseFloat(totals.totalExpense) || 0;

    return {
      month,
      totalIncome: income,
      totalExpense: expense,
      balance: income - expense,
      savingsRate:
        income > 0 ? Math.round(((income - expense) / income) * 100) : 0,
      count: parseInt(totals.count) || 0,
      byCategory: byCategory.map((c) => ({
        ...c,
        total: parseFloat(c.total),
        percentage:
          expense > 0 ? Math.round((parseFloat(c.total) / expense) * 100) : 0,
      })),
    };
  }
}
