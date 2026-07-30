import {
  Controller,
  Post,
  Get,
  Body,
  UseGuards,
  Request,
} from '@nestjs/common';
import { ApiBearerAuth, ApiTags, ApiOperation } from '@nestjs/swagger';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { AiService } from './ai.service';
import { AnalyzeDto } from './dto/analyze.dto';

@ApiTags('AI')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('ai')
export class AiController {
  constructor(private readonly svc: AiService) {}

  @Post('analyze')
  @ApiOperation({ summary: 'Análisis inteligente de gastos del mes' })
  analyze(@Request() req, @Body() dto: AnalyzeDto) {
    return this.svc.analyzeSpending(req.user.sub, dto.month, dto.question);
  }

  @Post('categorize')
  @ApiOperation({ summary: 'Categorizar una transacción automáticamente' })
  categorize(@Body() body: { description: string; amount: number }) {
    return this.svc.categorizeTransaction(body.description, body.amount);
  }

  @Get('tip')
  @ApiOperation({ summary: 'Consejo financiero personalizado del día' })
  tip(@Request() req) {
    return this.svc.getFinancialTip(req.user.sub);
  }
}
