import { IsString, IsOptional, IsIn, IsBoolean } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class CreateCategoryDto {
  @ApiProperty({ example: 'Alimentación' })
  @IsString()
  name: string;

  @ApiProperty({ example: 'expense', enum: ['income', 'expense', 'both'] })
  @IsIn(['income', 'expense', 'both'])
  type: string;

  @ApiProperty({ example: 'restaurant', required: false })
  @IsOptional()
  @IsString()
  icon?: string;

  @ApiProperty({ example: '#EF4444', required: false })
  @IsOptional()
  @IsString()
  color?: string;

  @ApiProperty({ example: 'uuid-categoria-padre', required: false })
  @IsOptional()
  @IsString()
  parentId?: string;
}
