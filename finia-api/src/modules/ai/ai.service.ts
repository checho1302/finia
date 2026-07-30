import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import Anthropic from '@anthropic-ai/sdk';
import { TransactionsService } from '../transactions/transactions.service';

@Injectable()
export class AiService {
  private readonly logger = new Logger(AiService.name);
  private readonly client: Anthropic;

  constructor(
    private readonly config: ConfigService,
    private readonly txService: TransactionsService,
  ) {
    this.client = new Anthropic({
      apiKey: this.config.get<string>('ANTHROPIC_API_KEY'),
    });
  }

  async analyzeSpending(userId: string, month?: string, question?: string) {
    const targetMonth = month ?? new Date().toISOString().slice(0, 7);
    const summary = await this.txService.getSummary(userId, targetMonth);

    const categoryBreakdown = summary.byCategory
      .map(
        (c) =>
          `- ${c.categoryName}: $${c.total.toLocaleString()} (${c.percentage}%)`,
      )
      .join('\n');

    const userQuestion =
      question ?? '¿Cuál es mi situación financiera y qué puedo mejorar?';

    const prompt = `Eres un asesor financiero personal experto en finanzas para América Latina.

El usuario tiene los siguientes datos financieros para ${targetMonth}:
- Ingresos totales: $${summary.totalIncome.toLocaleString()}
- Gastos totales: $${summary.totalExpense.toLocaleString()}
- Balance: $${summary.balance.toLocaleString()}
- Tasa de ahorro: ${summary.savingsRate}%
- Número de transacciones: ${summary.count}

Gastos por categoría:
${categoryBreakdown || 'Sin datos de categorías'}

Pregunta del usuario: ${userQuestion}

Responde en español de forma clara, amigable y práctica. Da consejos específicos basados en los datos. Máximo 250 palabras.`;

    const message = await this.client.messages.create({
      model: 'claude-opus-4-6',
      max_tokens: 500,
      messages: [{ role: 'user', content: prompt }],
    });

    const text =
      message.content[0].type === 'text' ? message.content[0].text : '';

    this.logger.log(`AI analysis for user ${userId}, month ${targetMonth}`);

    return {
      month: targetMonth,
      summary,
      analysis: text,
      model: message.model,
    };
  }

  async categorizeTransaction(description: string, amount: number) {
    const prompt = `Eres un clasificador de transacciones financieras para América Latina.

Transacción: "${description}" por $${amount}

Clasifica esta transacción en UNA de estas categorías:
alimentacion, transporte, entretenimiento, salud, educacion, hogar, ropa, tecnologia, restaurantes, viajes, servicios, mascotas, deporte, belleza, otros

Responde SOLO con el nombre de la categoría, sin explicación.`;

    const message = await this.client.messages.create({
      model: 'claude-haiku-4-5-20251001',
      max_tokens: 20,
      messages: [{ role: 'user', content: prompt }],
    });

    const category =
      message.content[0].type === 'text'
        ? message.content[0].text.trim().toLowerCase()
        : 'otros';

    return { category, description, amount };
  }

  async getFinancialTip(userId: string) {
    const month = new Date().toISOString().slice(0, 7);
    const summary = await this.txService.getSummary(userId, month);

    const prompt = `Eres un asesor financiero para América Latina.

El usuario tiene una tasa de ahorro de ${summary.savingsRate}% este mes, con ingresos de $${summary.totalIncome.toLocaleString()} y gastos de $${summary.totalExpense.toLocaleString()}.

Da UN consejo financiero corto, práctico y motivador. Máximo 2 oraciones. En español.`;

    const message = await this.client.messages.create({
      model: 'claude-haiku-4-5-20251001',
      max_tokens: 100,
      messages: [{ role: 'user', content: prompt }],
    });

    const tip =
      message.content[0].type === 'text' ? message.content[0].text.trim() : '';

    return { tip, savingsRate: summary.savingsRate };
  }
}
