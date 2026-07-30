import {
  IsEmail,
  IsString,
  MinLength,
  MaxLength,
  IsOptional,
  IsIn,
} from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';
import { Transform } from 'class-transformer';

export class RegisterDto {
  @ApiProperty({ example: 'maria@gmail.com' })
  @IsEmail({}, { message: 'Email inválido' })
  @Transform(({ value }) => value?.toLowerCase().trim())
  email: string;

  @ApiProperty({ example: 'María García' })
  @IsString()
  @MinLength(2)
  @MaxLength(100)
  fullName: string;

  @ApiProperty({ example: 'MiPassword123!' })
  @IsString()
  @MinLength(8, { message: 'Mínimo 8 caracteres' })
  password: string;

  @ApiProperty({ example: 'COP', required: false })
  @IsOptional()
  @IsIn(['COP', 'MXN', 'PEN', 'CLP', 'ARS', 'USD'])
  currency?: string;

  @ApiProperty({ example: 'es-CO', required: false })
  @IsOptional()
  @IsString()
  locale?: string;

  @ApiProperty({ example: 'America/Bogota', required: false })
  @IsOptional()
  @IsString()
  timezone?: string;
}
