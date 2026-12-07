#!/usr/bin/env ts-node

import migrationRunner from './migrate';
import seeder from './seed';
import pool from '../config/database';
import logger from '../config/logger';

const command = process.argv[2];
const args = process.argv.slice(3);

async function main() {
  try {
    switch (command) {
      case 'migrate:up':
        await migrationRunner.up();
        break;

      case 'migrate:down':
        const steps = parseInt(args[0]) || 1;
        await migrationRunner.down(steps);
        break;

      case 'migrate:status':
        await migrationRunner.status();
        break;

      case 'seed':
        await seeder.seed();
        break;

      case 'seed:clear':
        await seeder.clear();
        break;

      case 'seed:refresh':
        await seeder.clear();
        await migrationRunner.up();
        await seeder.seed();
        logger.info('✓ Database refreshed');
        break;

      default:
        console.log(`
        Usage: npm run [command]

        Available commands:
          migrate:up       - Run pending migrations
          migrate:down     - Rollback migrations (optional: number of steps)
          migrate:status   - Show migration status
          seed             - Seed database with sample data
          seed:clear       - Clear all data
          seed:refresh     - Clear, migrate, and seed

        Examples:
          npm run migrate:up
          npm run migrate:down 2
          npm run seed:refresh
        `);
    }

    // Close pool connection
    await pool.end();
    process.exit(0);
  } catch (error) {
    logger.error('Command failed:', error);
    process.exit(1);
  }
}

main();
