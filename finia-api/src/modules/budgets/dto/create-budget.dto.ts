import {
  IsString,
  IsNumber,
  IsPositive,
  IsOptional,
  IsIn,
  IsDateString,
  IsInt,
  Min,
  Max,
} from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class CreateBudgetDto {
  @ApiProperty({ example: 'Comida del mes' })
  @IsString()
  name: string;

  @ApiProperty({ example: 500000 })
  @IsNumber()
  @IsPositive()
  amount: number;

  @ApiProperty({
    example: 'monthly',
    enum: ['weekly', 'monthly', 'yearly', 'custom'],
  })
  @IsIn(['weekly', 'monthly', 'yearly', 'custom'])
  period: string;

  @ApiProperty({ example: 'uuid-categoria', required: false })
  @IsOptional()
  @IsString()
  categoryId?: string;

  @ApiProperty({ example: '2026-06-01' })
  @IsDateString()
  startDate: string;

  @ApiProperty({ example: '2026-06-30', required: false })
  @IsOptional()
  @IsDateString()
  endDate?: string;

  @ApiProperty({ example: 80, required: false })
  @IsOptional()
  @IsInt()
  @Min(1)
  @Max(100)
  alertThreshold?: number;
}
