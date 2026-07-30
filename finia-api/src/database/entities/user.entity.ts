import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  UpdateDateColumn,
  DeleteDateColumn,
  Index,
} from 'typeorm';

export enum SubscriptionPlan {
  FREE = 'free',
  PREMIUM = 'premium',
  FAMILY = 'family',
}

@Entity('users')
export class UserEntity {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column({ unique: true, length: 255 })
  @Index()
  email: string;

  @Column({ name: 'full_name', length: 255 })
  fullName: string;

  @Column({ name: 'avatar_url', nullable: true })
  avatarUrl?: string;

  @Column({ name: 'auth_provider', length: 50, default: 'email' })
  authProvider: string;

  @Column({ name: 'auth_provider_id', nullable: true })
  authProviderId?: string;

  @Column({ name: 'password_hash', nullable: true, select: false })
  passwordHash?: string;

  @Column({
    name: 'subscription_plan',
    type: 'enum',
    enum: SubscriptionPlan,
    default: SubscriptionPlan.FREE,
  })
  subscriptionPlan: SubscriptionPlan;

  @Column({
    name: 'subscription_expires_at',
    nullable: true,
    type: 'timestamptz',
  })
  subscriptionExpiresAt?: Date;

  @Column({ name: 'default_currency', length: 3, default: 'COP' })
  defaultCurrency: string;

  @Column({ length: 10, default: 'es-CO' })
  locale: string;

  @Column({ length: 50, default: 'America/Bogota' })
  timezone: string;

  @Column({ name: 'biometric_enabled', default: false })
  biometricEnabled: boolean;

  @Column({ name: 'is_active', default: true })
  isActive: boolean;

  @Column({ name: 'ai_interactions_count', default: 0 })
  aiInteractionsCount: number;

  @CreateDateColumn({ name: 'created_at' })
  createdAt: Date;

  @UpdateDateColumn({ name: 'updated_at' })
  updatedAt: Date;

  @DeleteDateColumn({ name: 'deleted_at' })
  deletedAt?: Date;

  get isPremium(): boolean {
    return (
      this.subscriptionPlan !== SubscriptionPlan.FREE &&
      (!this.subscriptionExpiresAt || this.subscriptionExpiresAt > new Date())
    );
  }
}
