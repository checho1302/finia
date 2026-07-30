import {
  Injectable,
  UnauthorizedException,
  ConflictException,
  Logger,
} from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import * as bcrypt from 'bcrypt';
import { v4 as uuidv4 } from 'uuid';
import { UserEntity } from '../../database/entities/user.entity';
import { AccountEntity } from '../../database/entities/account.entity';
import { RedisService } from '../../common/redis/redis.service';
import { RegisterDto } from './dto/register.dto';
import { LoginDto } from './dto/login.dto';

const REFRESH_TTL = 30 * 24 * 60 * 60;

@Injectable()
export class AuthService {
  private readonly logger = new Logger(AuthService.name);

  constructor(
    @InjectRepository(UserEntity)
    private readonly userRepo: Repository<UserEntity>,
    @InjectRepository(AccountEntity)
    private readonly accountRepo: Repository<AccountEntity>,
    private readonly jwtService: JwtService,
    private readonly redis: RedisService,
  ) {}

  async register(dto: RegisterDto) {
    const exists = await this.userRepo.findOne({
      where: { email: dto.email },
    });
    if (exists) throw new ConflictException('El email ya está registrado');

    const passwordHash = await bcrypt.hash(dto.password, 12);

    const user = await this.userRepo.save(
      this.userRepo.create({
        email: dto.email,
        fullName: dto.fullName,
        passwordHash,
        authProvider: 'email',
        defaultCurrency: dto.currency ?? 'COP',
        locale: dto.locale ?? 'es-CO',
        timezone: dto.timezone ?? 'America/Bogota',
      }),
    );

    await this.accountRepo.save(
      this.accountRepo.create({
        userId: user.id,
        name: 'Cuenta principal',
        type: 'checking',
        balance: 0,
        currency: user.defaultCurrency,
        color: '#6366F1',
        icon: 'account_balance',
      }),
    );

    this.logger.log(`Nuevo usuario: ${user.email}`);
    return this.buildTokens(user);
  }

  async login(dto: LoginDto) {
    const user = await this.userRepo.findOne({
      where: { email: dto.email, isActive: true },
      select: {
        id: true,
        email: true,
        fullName: true,
        avatarUrl: true,
        passwordHash: true,
        subscriptionPlan: true,
        defaultCurrency: true,
        locale: true,
        isActive: true,
      },
    });

    if (!user) throw new UnauthorizedException('Credenciales inválidas');

    const valid = await bcrypt.compare(dto.password, user.passwordHash);
    if (!valid) throw new UnauthorizedException('Credenciales inválidas');

    return this.buildTokens(user);
  }

  async refreshTokens(token: string) {
    const userId = await this.redis.get(`refresh:${token}`);
    if (!userId) throw new UnauthorizedException('Token expirado o inválido');

    const user = await this.userRepo.findOne({
      where: { id: userId, isActive: true },
    });
    if (!user) throw new UnauthorizedException('Usuario no encontrado');

    await this.redis.del(`refresh:${token}`);
    return this.buildTokens(user);
  }

  async logout(token: string) {
    await this.redis.del(`refresh:${token}`);
  }

  private async buildTokens(user: UserEntity) {
    const accessToken = this.jwtService.sign({
      sub: user.id,
      email: user.email,
      plan: user.subscriptionPlan ?? 'free',
    });

    const refreshToken = uuidv4();
    await this.redis.setex(`refresh:${refreshToken}`, REFRESH_TTL, user.id);

    return {
      accessToken,
      refreshToken,
      expiresIn: 15 * 60,
      user: {
        id: user.id ?? '',
        email: user.email ?? '',
        fullName: user.fullName ?? '',
        avatarUrl: user.avatarUrl ?? '',
        subscriptionPlan: user.subscriptionPlan ?? 'free',
        defaultCurrency: user.defaultCurrency ?? 'COP',
        locale: user.locale ?? 'es-CO',
      },
    };
  }
}
