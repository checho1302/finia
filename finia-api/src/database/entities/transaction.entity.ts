import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  UpdateDateColumn,
  DeleteDateColumn,
  ManyToOne,
  JoinColumn,
  Index,
} from 'typeorm';
import { UserEntity } from './user.entity';
import { AccountEntity } from './account.entity';
import { CategoryEntity } from './category.entity';

@Entity('transactions')
@Index(['userId', 'transactionDate'])
export class TransactionEntity {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column({ name: 'user_id' })
  @Index()
  userId: string;

  @Column({ name: 'account_id' })
  accountId: string;

  @Column({ name: 'category_id', nullable: true })
  categoryId?: string;

  @Column({ type: 'decimal', precision: 15, scale: 2 })
  amount: number;

  @Column({ length: 3 })
  currency: string;

  @Column({ length: 10 })
  type: string;

  @Column({ nullable: true, length: 500 })
  description?: string;

  @Column({ name: 'ai_generated_description', nullable: true, length: 500 })
  aiGeneratedDescription?: string;

  @Column({ name: 'transaction_date', type: 'date' })
  @Index()
  transactionDate: string;

  @Column({ name: 'payment_method', nullable: true, length: 30 })
  paymentMethod?: string;

  @Column({ type: 'text', array: true, default: '{}' })
  tags: string[];

  @Column({ name: 'receipt_url', nullable: true })
  receiptUrl?: string;

  @Column({ name: 'is_recurring', default: false })
  isRecurring: boolean;

  @Column({ length: 20, default: 'manual' })
  source: string;

  @Column({ name: 'ai_metadata', type: 'jsonb', nullable: true })
  aiMetadata?: Record<string, any>;

  @CreateDateColumn({ name: 'created_at' })
  createdAt: Date;

  @UpdateDateColumn({ name: 'updated_at' })
  updatedAt: Date;

  @DeleteDateColumn({ name: 'deleted_at' })
  deletedAt?: Date;

  @ManyToOne(() => UserEntity)
  @JoinColumn({ name: 'user_id' })
  user: UserEntity;

  @ManyToOne(() => AccountEntity)
  @JoinColumn({ name: 'account_id' })
  account: AccountEntity;

  @ManyToOne(() => CategoryEntity, { nullable: true })
  @JoinColumn({ name: 'category_id' })
  category?: CategoryEntity;
}
