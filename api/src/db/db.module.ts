import { Global, Inject, Module, OnApplicationShutdown } from '@nestjs/common';
import { Pool, types } from 'pg';

export const POOL = Symbol('POOL');

types.setTypeParser(1114, (v) => v.replace(' ', 'T'));
types.setTypeParser(1082, (v) => v);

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
