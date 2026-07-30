import { Injectable, NotFoundException, Logger } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { CategoryEntity } from '../../database/entities/category.entity';
import { CreateCategoryDto } from './dto/create-category.dto';

@Injectable()
export class CategoriesService {
  private readonly logger = new Logger(CategoriesService.name);

  constructor(
    @InjectRepository(CategoryEntity)
    private readonly repo: Repository<CategoryEntity>,
  ) {}

  async create(userId: string, dto: CreateCategoryDto) {
    const category = this.repo.create({
      userId,
      name: dto.name,
      type: dto.type,
      icon: dto.icon ?? 'category',
      color: dto.color ?? '#6366F1',
      parentId: dto.parentId,
      isSystem: false,
    });
    const saved = await this.repo.save(category);
    this.logger.log(`Categoría creada: ${saved.id}`);
    return saved;
  }

  async findAll(userId: string, type?: string) {
    const q = this.repo
      .createQueryBuilder('c')
      .where('(c.user_id = :userId OR c.is_system = true)', { userId })
      .orderBy('c.is_system', 'DESC')
      .addOrderBy('c.sort_order', 'ASC')
      .addOrderBy('c.name', 'ASC');

    if (type)
      q.andWhere('c.type IN (:...types)', {
        types: type === 'both' ? ['income', 'expense', 'both'] : [type, 'both'],
      });

    return q.getMany();
  }

  async findOne(id: string) {
    const cat = await this.repo.findOne({ where: { id } });
    if (!cat) throw new NotFoundException('Categoría no encontrada');
    return cat;
  }

  async update(userId: string, id: string, dto: Partial<CreateCategoryDto>) {
    const cat = await this.repo.findOne({ where: { id, userId } });
    if (!cat) throw new NotFoundException('Categoría no encontrada');
    if (dto.name) cat.name = dto.name;
    if (dto.icon) cat.icon = dto.icon;
    if (dto.color) cat.color = dto.color;
    return this.repo.save(cat);
  }

  async remove(userId: string, id: string) {
    const cat = await this.repo.findOne({ where: { id, userId } });
    if (!cat) throw new NotFoundException('Categoría no encontrada');
    await this.repo.delete(id);
  }

  async seedSystemCategories() {
    // Re-seed if icons look like material icon names (migration to emojis)
    const existing = await this.repo.find({ where: { isSystem: true } });
    if (existing.length > 0) {
      const needsMigration = existing.some(c => !c.icon.includes('\\u') && c.icon.length > 4 && !['🍔','🚌','🏠','💊','📚','🎬','🛒','📄','📱','👗','🐶','💪','🍽️','💸','💼','💻','📈','🛍️','🎁','💰'].includes(c.icon));
      if (!needsMigration) return;
      await this.repo.delete({ isSystem: true });
    }

    const categories = [
      { name: 'Alimentación', type: 'expense', icon: '🍔', color: '#EF4444', sortOrder: 1 },
      { name: 'Transporte', type: 'expense', icon: '🚌', color: '#F97316', sortOrder: 2 },
      { name: 'Vivienda', type: 'expense', icon: '🏠', color: '#EAB308', sortOrder: 3 },
      { name: 'Salud', type: 'expense', icon: '💊', color: '#22C55E', sortOrder: 4 },
      { name: 'Educación', type: 'expense', icon: '📚', color: '#3B82F6', sortOrder: 5 },
      { name: 'Entretenimiento', type: 'expense', icon: '🎬', color: '#8B5CF6', sortOrder: 6 },
      { name: 'Mercado', type: 'expense', icon: '🛒', color: '#84CC16', sortOrder: 7 },
      { name: 'Servicios', type: 'expense', icon: '📄', color: '#F59E0B', sortOrder: 8 },
      { name: 'Suscripciones', type: 'expense', icon: '📱', color: '#6366F1', sortOrder: 9 },
      { name: 'Ropa', type: 'expense', icon: '👗', color: '#EC4899', sortOrder: 10 },
      { name: 'Mascotas', type: 'expense', icon: '🐶', color: '#14B8A6', sortOrder: 11 },
      { name: 'Deporte', type: 'expense', icon: '💪', color: '#0EA5E9', sortOrder: 12 },
      { name: 'Restaurantes', type: 'expense', icon: '🍽️', color: '#F43F5E', sortOrder: 13 },
      { name: 'Otros gastos', type: 'expense', icon: '💸', color: '#6B7280', sortOrder: 14 },
      { name: 'Salario', type: 'income', icon: '💼', color: '#22C55E', sortOrder: 1 },
      { name: 'Freelance', type: 'income', icon: '💻', color: '#3B82F6', sortOrder: 2 },
      { name: 'Inversiones', type: 'income', icon: '📈', color: '#8B5CF6', sortOrder: 3 },
      { name: 'Ventas', type: 'income', icon: '🛍️', color: '#F97316', sortOrder: 4 },
      { name: 'Bonificación', type: 'income', icon: '🎁', color: '#F59E0B', sortOrder: 5 },
      { name: 'Otros ingresos', type: 'income', icon: '💰', color: '#06B6D4', sortOrder: 6 },
    ];

    for (const cat of categories) {
      await this.repo.save(this.repo.create({ ...cat, isSystem: true }));
    }

    this.logger.log('Categorías del sistema creadas');
  }
}
