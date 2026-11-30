import { Controller, Get, Inject } from '@nestjs/common';
import { Pool } from 'pg';
import { POOL } from '../db/db.module';

/** Para comprobar desde el navegador o el video que API y base responden. */
@Controller('api/salud')
export class SaludController {
  constructor(@Inject(POOL) private readonly pool: Pool) {}

  @Get()
  async salud() {
    try {
      await this.pool.query('SELECT 1');
      return { ok: true, baseDeDatos: true };
    } catch {
      return { ok: true, baseDeDatos: false };
    }
  }
}
