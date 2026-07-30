import {
  Controller,
  Get,
  Post,
  Patch,
  Delete,
  Body,
  Param,
  UseGuards,
  Request,
} from '@nestjs/common';
import { ApiBearerAuth, ApiTags, ApiOperation } from '@nestjs/swagger';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { GoalsService } from './goals.service';
import { CreateGoalDto } from './dto/create-goal.dto';

@ApiTags('Goals')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('goals')
export class GoalsController {
  constructor(private readonly svc: GoalsService) {}

  @Post()
  @ApiOperation({ summary: 'Crear meta de ahorro' })
  create(@Request() req, @Body() dto: CreateGoalDto) {
    return this.svc.create(req.user.sub, dto);
  }

  @Get()
  @ApiOperation({ summary: 'Listar mis metas' })
  findAll(@Request() req) {
    return this.svc.findAll(req.user.sub);
  }

  @Get(':id')
  findOne(@Request() req, @Param('id') id: string) {
    return this.svc.findOne(req.user.sub, id);
  }

  @Patch(':id/add-funds')
  @ApiOperation({ summary: 'Agregar fondos a la meta' })
  addFunds(
    @Request() req,
    @Param('id') id: string,
    @Body() body: { amount: number },
  ) {
    return this.svc.addFunds(req.user.sub, id, body.amount);
  }

  @Patch(':id')
  update(
    @Request() req,
    @Param('id') id: string,
    @Body() dto: Partial<CreateGoalDto>,
  ) {
    return this.svc.update(req.user.sub, id, dto);
  }

  @Delete(':id')
  remove(@Request() req, @Param('id') id: string) {
    return this.svc.remove(req.user.sub, id);
  }
}
