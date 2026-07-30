import {
  IsString,
  IsNumber,
  IsPositive,
  IsIn,
  IsOptional,
  IsDateString,
  IsArray,
} from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class CreateTransactionDto {
  @ApiProperty({ example: 45000 })
  @IsNumber()
  @IsPositive()
  amount: number;

  @ApiProperty({ example: 'COP' })
  @IsString()
  currency: string;

  @ApiProperty({ example: 'expense', enum: ['income', 'expense', 'transfer'] })
  @IsIn(['income', 'expense', 'transfer'])
  type: string;

  @ApiProperty({ example: 'uuid-de-la-cuenta' })
  @IsString()
  accountId: string;

  @ApiProperty({ example: 'uuid-de-categoria', required: false })
  @IsOptional()
  @IsString()
  categoryId?: string;

  @ApiProperty({ example: 'Almuerzo en restaurante', required: false })
  @IsOptional()
  @IsString()
  description?: string;

  @ApiProperty({ example: '2026-06-03', required: false })
  @IsOptional()
  @IsDateString()
  date?: string;

  @ApiProperty({ example: 'cash', required: false })
  @IsOptional()
  @IsString()
  paymentMethod?: string;

  @ApiProperty({ example: ['comida', 'trabajo'], required: false })
  @IsOptional()
  @IsArray()
  tags?: string[];

  @ApiProperty({ example: 'manual', required: false })
  @IsOptional()
  @IsString()
  source?: string;
}
