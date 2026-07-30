import { ApiPropertyOptional } from '@nestjs/swagger';
import { IsString, IsOptional } from 'class-validator';

export class AnalyzeDto {
  @ApiPropertyOptional({ example: '2025-06' })
  @IsString()
  @IsOptional()
  month?: string;

  @ApiPropertyOptional({ example: '¿En qué gasto más dinero?' })
  @IsString()
  @IsOptional()
  question?: string;
}
