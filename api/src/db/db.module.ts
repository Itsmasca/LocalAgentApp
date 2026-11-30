import { Global, Inject, Module, OnApplicationShutdown } from '@nestjs/common';
import { Pool, types } from 'pg';

/** Token de inyección del pool de conexiones. */
export const POOL = Symbol('POOL');

// `emitido_en` (TIMESTAMP sin zona) y `proxima_visita` (DATE) se devuelven tal
// cual vienen de Postgres, como texto. Así no se corren por la zona horaria del
// servidor: son la hora y el día del teléfono del técnico.
types.setTypeParser(1114, (v) => v.replace(' ', 'T')); // TIMESTAMP
types.setTypeParser(1082, (v) => v); // DATE

/**
 * Pool de PostgreSQL disponible en toda la app (capa de datos).
 * La URL viene de DATABASE_URL (docker-compose.yml / .env.example).
 */
@Global()
@Module({
  providers: [
    {
      provide: POOL,
      useFactory: () =>
        new Pool({
          connectionString:
            process.env.DATABASE_URL ??
            'postgres://bitacora:bitacora@localhost:5432/bitacora',
          max: 10,
        }),
    },
  ],
  exports: [POOL],
})
export class DbModule implements OnApplicationShutdown {
  constructor(@Inject(POOL) private readonly pool: Pool) {}

  async onApplicationShutdown() {
    await this.pool.end();
  }
}
