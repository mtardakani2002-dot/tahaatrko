import fs from 'fs';
import path from 'path';
import pool from '../config/database';
import logger from '../config/logger';

interface Migration {
  name: string;
  up: string;
  down: string;
}

class MigrationRunner {
  private migrationsDir = path.join(__dirname, 'migrations');
  private migrationsTableName = 'schema_migrations';

  /**
   * Initialize migrations table
   */
  async initMigrationsTable(): Promise<void> {
    const client = await pool.connect();
    try {
      await client.query(`
        CREATE TABLE IF NOT EXISTS ${this.migrationsTableName} (
          id SERIAL PRIMARY KEY,
          name VARCHAR(255) UNIQUE NOT NULL,
          executed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        );
      `);
      logger.info('Migrations table initialized');
    } finally {
      client.release();
    }
  }

  /**
   * Get all executed migrations
   */
  async getExecutedMigrations(): Promise<string[]> {
    const client = await pool.connect();
    try {
      const result = await client.query(
        `SELECT name FROM ${this.migrationsTableName} ORDER BY executed_at`
      );
      return result.rows.map(row => row.name);
    } finally {
      client.release();
    }
  }

  /**
   * Get all migration files
   */
  getMigrationFiles(): string[] {
    if (!fs.existsSync(this.migrationsDir)) {
      return [];
    }
    return fs.readdirSync(this.migrationsDir)
      .filter(file => file.endsWith('.sql'))
      .sort();
  }

  /**
   * Run up migrations
   */
  async up(): Promise<void> {
    await this.initMigrationsTable();

    const executedMigrations = await this.getExecutedMigrations();
    const allMigrations = this.getMigrationFiles();
    const pendingMigrations = allMigrations.filter(
      m => !executedMigrations.includes(m)
    );

    if (pendingMigrations.length === 0) {
      logger.info('No pending migrations');
      return;
    }

    const client = await pool.connect();
    try {
      await client.query('BEGIN');

      for (const migration of pendingMigrations) {
        logger.info(`Running migration: ${migration}`);
        const migrationPath = path.join(this.migrationsDir, migration);
        const sql = fs.readFileSync(migrationPath, 'utf-8');

        await client.query(sql);
        await client.query(
          `INSERT INTO ${this.migrationsTableName} (name) VALUES ($1)`,
          [migration]
        );
        logger.info(`✓ Completed: ${migration}`);
      }

      await client.query('COMMIT');
      logger.info(`All ${pendingMigrations.length} migrations executed successfully`);
    } catch (error) {
      await client.query('ROLLBACK');
      logger.error('Migration failed:', error);
      throw error;
    } finally {
      client.release();
    }
  }

  /**
   * Run down migrations (rollback last N migrations)
   */
  async down(steps: number = 1): Promise<void> {
    await this.initMigrationsTable();

    const executedMigrations = await this.getExecutedMigrations();
    const toRollback = executedMigrations.slice(-steps);

    if (toRollback.length === 0) {
      logger.info('No migrations to rollback');
      return;
    }

    const client = await pool.connect();
    try {
      await client.query('BEGIN');

      for (const migration of toRollback.reverse()) {
        logger.info(`Rolling back: ${migration}`);
        const migrationPath = path.join(this.migrationsDir, migration);

        if (!fs.existsSync(migrationPath)) {
          throw new Error(`Migration file not found: ${migration}`);
        }

        // Extract down SQL if migration format supports it
        const sql = fs.readFileSync(migrationPath, 'utf-8');
        const downMatch = sql.match(/-- DOWN\s*\n([\s\S]*?)(?=-- DOWN|$)/);

        if (downMatch && downMatch[1]) {
          await client.query(downMatch[1]);
        }

        await client.query(
          `DELETE FROM ${this.migrationsTableName} WHERE name = $1`,
          [migration]
        );
        logger.info(`✓ Rolled back: ${migration}`);
      }

      await client.query('COMMIT');
      logger.info(`${toRollback.length} migration(s) rolled back`);
    } catch (error) {
      await client.query('ROLLBACK');
      logger.error('Rollback failed:', error);
      throw error;
    } finally {
      client.release();
    }
  }

  /**
   * Get migration status
   */
  async status(): Promise<void> {
    await this.initMigrationsTable();

    const executedMigrations = await this.getExecutedMigrations();
    const allMigrations = this.getMigrationFiles();

    console.log('\n📊 Migration Status:\n');
    console.log('Executed:');
    executedMigrations.forEach(m => console.log(`  ✓ ${m}`));

    const pending = allMigrations.filter(m => !executedMigrations.includes(m));
    if (pending.length > 0) {
      console.log('\nPending:');
      pending.forEach(m => console.log(`  ⏳ ${m}`));
    } else {
      console.log('\n✨ All migrations executed');
    }
  }
}

export default new MigrationRunner();
