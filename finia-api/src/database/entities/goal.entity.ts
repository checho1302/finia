import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  UpdateDateColumn,
  ManyToOne,
  JoinColumn,
  Index,
} from 'typeorm';
import { UserEntity } from './user.entity';

@Entity('goals')
export class GoalEntity {
  @PrimaryGeneratedColumn('uuid') id: string;

  @Column({ name: 'user_id' })
  @Index()
  userId: string;

  @Column({ length: 100 }) name: string;
  @Column({ length: 255, nullable: true }) description?: string;

  @Column({ type: 'decimal', precision: 15, scale: 2, name: 'target_amount' })
  targetAmount: number;

  @Column({
    type: 'decimal',
    precision: 15,
    scale: 2,
    name: 'current_amount',
    default: 0,
  })
  currentAmount: number;

  @Column({ length: 10, default: 'COP' }) currency: string;

  @Column({ name: 'target_date', type: 'date', nullable: true })
  targetDate?: string;

  @Column({ length: 30, default: 'in_progress' }) status: string; // in_progress | completed | cancelled

  @Column({ length: 50, nullable: true }) icon?: string;
  @Column({ length: 20, nullable: true }) color?: string;

  @CreateDateColumn({ name: 'created_at' }) createdAt: Date;
  @UpdateDateColumn({ name: 'updated_at' }) updatedAt: Date;

  @ManyToOne(() => UserEntity)
  @JoinColumn({ name: 'user_id' })
  user: UserEntity;

  get progressPercent(): number {
    if (!this.targetAmount || +this.targetAmount === 0) return 0;
    return Math.min(
      100,
      Math.round((+this.currentAmount / +this.targetAmount) * 100),
    );
  }
}
