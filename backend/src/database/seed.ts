import pool from '../config/database';
import logger from '../config/logger';
import bcrypt from 'bcrypt';

class DatabaseSeeder {
  /**
   * Seed all data
   */
  async seed(): Promise<void> {
    const client = await pool.connect();
    try {
      await client.query('BEGIN');

      logger.info('Seeding geographic data...');
      await this.seedGeographic(client);

      logger.info('Seeding skill categories and skills...');
      await this.seedSkills(client);

      logger.info('Seeding users...');
      await this.seedUsers(client);

      logger.info('Seeding badges...');
      await this.seedBadges(client);

      await client.query('COMMIT');
      logger.info('✓ Database seeded successfully');
    } catch (error) {
      await client.query('ROLLBACK');
      logger.error('Seed failed:', error);
      throw error;
    } finally {
      client.release();
    }
  }

  /**
   * Seed geographic hierarchy
   */
  private async seedGeographic(client: any): Promise<void> {
    // Check if data already exists
    const countryCheck = await client.query(
      "SELECT COUNT(*) FROM countries WHERE code = 'IR'"
    );

    if (countryCheck.rows[0].count > 0) {
      logger.info('Geographic data already seeded');
      return;
    }

    // Insert Iran
    const countryResult = await client.query(
      "INSERT INTO countries (name_fa, name_en, code) VALUES ($1, $2, $3) RETURNING id",
      ['ایران', 'Iran', 'IR']
    );
    const countryId = countryResult.rows[0].id;

    // Insert Tehran
    const cityResult = await client.query(
      "INSERT INTO cities (country_id, name_fa, name_en, location) VALUES ($1, $2, $3, ST_GeogFromText($4)) RETURNING id",
      [countryId, 'تهران', 'Tehran', 'POINT(51.4231 35.7219)']
    );
    const cityId = cityResult.rows[0].id;

    // Insert districts
    const districts = [
      { number: 1, name_fa: 'منطقه ۱', name_en: 'District 1' },
      { number: 2, name_fa: 'منطقه ۲', name_en: 'District 2' },
      { number: 3, name_fa: 'منطقه ۳', name_en: 'District 3' },
    ];

    for (const district of districts) {
      await client.query(
        'INSERT INTO districts (city_id, name_fa, name_en, district_number) VALUES ($1, $2, $3, $4)',
        [cityId, district.name_fa, district.name_en, district.number]
      );
    }

    // Insert neighborhoods
    const neighborhoods = [
      {
        district: 'District 1',
        name_fa: 'نیاوران',
        name_en: 'Niavaran',
        point: 'POINT(51.4703 35.8156)',
      },
      {
        district: 'District 1',
        name_fa: 'تهران پارس',
        name_en: 'Tehran Pars',
        point: 'POINT(51.5231 35.7719)',
      },
      {
        district: 'District 2',
        name_fa: 'شیراز',
        name_en: 'Shiraz',
        point: 'POINT(51.3231 35.6719)',
      },
    ];

    for (const neighborhood of neighborhoods) {
      const districtResult = await client.query(
        "SELECT id FROM districts WHERE name_en = $1",
        [neighborhood.district]
      );

      if (districtResult.rows.length > 0) {
        await client.query(
          'INSERT INTO neighborhoods (district_id, name_fa, name_en, center_point) VALUES ($1, $2, $3, ST_GeogFromText($4))',
          [districtResult.rows[0].id, neighborhood.name_fa, neighborhood.name_en, neighborhood.point]
        );
      }
    }
  }

  /**
   * Seed skill categories and skills
   */
  private async seedSkills(client: any): Promise<void> {
    // Check if skills already exist
    const skillCheck = await client.query("SELECT COUNT(*) FROM skill_categories");

    if (skillCheck.rows[0].count > 0) {
      logger.info('Skills already seeded');
      return;
    }

    const categories = [
      { name_fa: 'فناوری اطلاعات', name_en: 'IT & Technology', icon: 'computer', order: 1 },
      { name_fa: 'خدمات فنی', name_en: 'Technical Services', icon: 'tools', order: 2 },
      { name_fa: 'زیبایی و سلامت', name_en: 'Beauty & Health', icon: 'scissors', order: 3 },
      { name_fa: 'آموزش', name_en: 'Education', icon: 'book', order: 4 },
      { name_fa: 'خانه و باغبانی', name_en: 'Home & Garden', icon: 'home', order: 5 },
      { name_fa: 'هنر و طراحی', name_en: 'Art & Design', icon: 'palette', order: 6 },
    ];

    for (const cat of categories) {
      await client.query(
        'INSERT INTO skill_categories (name_fa, name_en, icon, sort_order) VALUES ($1, $2, $3, $4)',
        [cat.name_fa, cat.name_en, cat.icon, cat.order]
      );
    }

    // Insert skills
    const skills = [
      {
        category: 'IT & Technology',
        name_fa: 'برنامه‌نویسی',
        name_en: 'Programming',
        rate: 38,
        tool: 1.2,
        age: 16,
      },
      {
        category: 'IT & Technology',
        name_fa: 'طراحی وب',
        name_en: 'Web Design',
        rate: 30,
        tool: 1.15,
        age: 16,
      },
      {
        category: 'Technical Services',
        name_fa: 'لوله‌کشی',
        name_en: 'Plumbing',
        rate: 22,
        tool: 1.25,
        age: 20,
      },
      {
        category: 'Technical Services',
        name_fa: 'برق‌کاری',
        name_en: 'Electrical Work',
        rate: 24,
        tool: 1.25,
        age: 20,
      },
      {
        category: 'Beauty & Health',
        name_fa: 'آرایشگری',
        name_en: 'Hairdressing',
        rate: 10,
        tool: 1.15,
        age: 18,
      },
      {
        category: 'Education',
        name_fa: 'تدریس ریاضی',
        name_en: 'Math Tutoring',
        rate: 15,
        tool: 1.0,
        age: 16,
      },
      {
        category: 'Home & Garden',
        name_fa: 'نظافت منزل',
        name_en: 'House Cleaning',
        rate: 8,
        tool: 1.05,
        age: 18,
      },
      {
        category: 'Art & Design',
        name_fa: 'طراحی گرافیک',
        name_en: 'Graphic Design',
        rate: 28,
        tool: 1.15,
        age: 16,
      },
    ];

    for (const skill of skills) {
      const categoryResult = await client.query(
        'SELECT id FROM skill_categories WHERE name_en = $1',
        [skill.category]
      );

      if (categoryResult.rows.length > 0) {
        await client.query(
          'INSERT INTO skills (category_id, name_fa, name_en, base_rate_per_hour, tool_cost_multiplier, min_age) VALUES ($1, $2, $3, $4, $5, $6)',
          [
            categoryResult.rows[0].id,
            skill.name_fa,
            skill.name_en,
            skill.rate,
            skill.tool,
            skill.age,
          ]
        );
      }
    }
  }

  /**
   * Seed sample users
   */
  private async seedUsers(client: any): Promise<void> {
    // Check if users already exist (excluding system users)
    const userCheck = await client.query(
      "SELECT COUNT(*) FROM users WHERE deleted_at IS NULL LIMIT 1"
    );

    if (userCheck.rows[0].count > 0) {
      logger.info('Users already seeded');
      return;
    }

    const neighborhood = await client.query(
      "SELECT id FROM neighborhoods WHERE name_en = 'Niavaran' LIMIT 1"
    );

    if (neighborhood.rows.length === 0) {
      logger.warn('Neighborhoods not found, skipping user seed');
      return;
    }

    const neighborhoodId = neighborhood.rows[0].id;

    const users = [
      {
        mobile: '09123456789',
        national_id: '0012345678',
        first_name: 'علی',
        last_name: 'محمدی',
        birth_date: '1985-05-15',
        gender: 'male',
      },
      {
        mobile: '09124567890',
        national_id: '0012345679',
        first_name: 'فاطمه',
        last_name: 'احمدی',
        birth_date: '1990-03-20',
        gender: 'female',
      },
      {
        mobile: '09125678901',
        national_id: '0012345680',
        first_name: 'رضا',
        last_name: 'حسنی',
        birth_date: '1988-07-10',
        gender: 'male',
      },
    ];

    for (const user of users) {
      const passwordHash = await bcrypt.hash('password123', 10);
      await client.query(
        `INSERT INTO users 
        (mobile_number, national_id, first_name, last_name, password_hash, birth_date, gender, age_group, neighborhood_id, is_verified, id_verified, coin_balance)
        VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12)`,
        [
          user.mobile,
          user.national_id,
          user.first_name,
          user.last_name,
          passwordHash,
          user.birth_date,
          user.gender,
          'adult',
          neighborhoodId,
          true,
          true,
          500,
        ]
      );
    }

    logger.info('✓ Sample users created');
  }

  /**
   * Seed badges
   */
  private async seedBadges(client: any): Promise<void> {
    // Check if badges already exist
    const badgeCheck = await client.query('SELECT COUNT(*) FROM badges');

    if (badgeCheck.rows[0].count > 0) {
      logger.info('Badges already seeded');
      return;
    }

    const badges = [
      {
        name_fa: 'اولین تبادل',
        name_en: 'First Swap',
        description_fa: 'برای اولین تبادل موفق',
        description_en: 'Earned after first successful swap',
        type: 'swaps_count',
        value: 1,
        rarity: 'common',
      },
      {
        name_fa: '۱۰ تبادل',
        name_en: '10 Swaps',
        description_fa: 'برای ۱۰ تبادل موفق',
        description_en: 'Earned after 10 successful swaps',
        type: 'swaps_count',
        value: 10,
        rarity: 'rare',
      },
      {
        name_fa: '۵۰ تبادل',
        name_en: '50 Swaps',
        description_fa: 'برای ۵۰ تبادل موفق',
        description_en: 'Earned after 50 successful swaps',
        type: 'swaps_count',
        value: 50,
        rarity: 'epic',
      },
      {
        name_fa: '۵ ستاره',
        name_en: '5-Star Rating',
        description_fa: 'رتبه‌بندی میانگین بالای ۴٫۵',
        description_en: 'Average rating above 4.5 stars',
        type: 'rating_threshold',
        value: 45,
        rarity: 'epic',
      },
      {
        name_fa: 'متخصص',
        name_en: 'Specialist',
        description_fa: '۵ یا بیشتر مهارت تایید شده',
        description_en: '5+ verified skills',
        type: 'skill_mastery',
        value: 5,
        rarity: 'rare',
      },
    ];

    for (const badge of badges) {
      await client.query(
        `INSERT INTO badges (name_fa, name_en, description_fa, description_en, requirement_type, requirement_value, rarity)
        VALUES ($1, $2, $3, $4, $5, $6, $7)`,
        [
          badge.name_fa,
          badge.name_en,
          badge.description_fa,
          badge.description_en,
          badge.type,
          badge.value,
          badge.rarity,
        ]
      );
    }

    logger.info('✓ Badges created');
  }

  /**
   * Clear all data (dangerous!)
   */
  async clear(): Promise<void> {
    const client = await pool.connect();
    try {
      await client.query('BEGIN');

      // Clear tables in reverse order of foreign key dependencies
      const tables = [
        'user_badges',
        'notifications',
        'messages',
        'conversations',
        'ratings',
        'disputes',
        'transactions',
        'swaps',
        'user_skills',
        'users',
        'skills',
        'skill_categories',
        'neighborhoods',
        'districts',
        'cities',
        'countries',
        'schema_migrations',
      ];

      for (const table of tables) {
        await client.query(`TRUNCATE TABLE ${table} CASCADE`);
        logger.info(`Cleared ${table}`);
      }

      await client.query('COMMIT');
      logger.info('✓ Database cleared');
    } catch (error) {
      await client.query('ROLLBACK');
      logger.error('Clear failed:', error);
      throw error;
    } finally {
      client.release();
    }
  }
}

export default new DatabaseSeeder();
