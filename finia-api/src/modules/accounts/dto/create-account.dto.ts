import { IsString, IsOptional, IsIn, IsNumber } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class CreateAccountDto {
  @ApiProperty({ example: 'Cuenta Bancolombia' })
  @IsString()
  name: string;

  @ApiProperty({
    example: 'checking',
    enum: ['checking', 'savings', 'cash', 'credit_card', 'investment', 'other'],
  })
  @IsIn(['checking', 'savings', 'cash', 'credit_card', 'investment', 'other'])
  type: string;

  @ApiProperty({ example: 'COP' })
  @IsString()
  currency: string;

  @ApiProperty({ example: 0, required: false })
  @IsOptional()
  @IsNumber()
  initialBalance?: number;

  @ApiProperty({ example: '#6366F1', required: false })
  @IsOptional()
  @IsString()
  color?: string;

  @ApiProperty({ example: 'account_balance', required: false })
  @IsOptional()
  @IsString()
  icon?: string;
}
