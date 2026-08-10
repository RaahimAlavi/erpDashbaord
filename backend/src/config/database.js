/**
 * Database connection pool.
 *
 * This is intentionally NOT wired up yet because we haven't inspected the
 * real SQL schema. When USE_DUMMY_DATA=false, this pool will be used by the
 * repositories/ layer. Until then, repositories read from the in-memory
 * dummy dataset in repositories/dummyData.js.
 *
 * Swap `mysql2` for `pg` / `mssql` / `sqlite3` here once we know the real
 * database engine - nothing outside this file needs to change.
 */

const mysql = require("mysql2/promise");

let pool = null;

function getPool() {
  if (process.env.USE_DUMMY_DATA === "true") {
    throw new Error(
      "getPool() called while USE_DUMMY_DATA=true. Repositories should not hit the DB in dummy mode."
    );
  }

  if (!pool) {
    pool = mysql.createPool({
      host: process.env.DATABASE_HOST,
      port: Number(process.env.DATABASE_PORT) || 3306,
      user: process.env.DATABASE_USER,
      password: process.env.DATABASE_PASSWORD,
      database: process.env.DATABASE_NAME,
      waitForConnections: true,
      connectionLimit: 10,
      queueLimit: 0,
      dateStrings: true,
    });
  }

  return pool;
}

module.exports = { getPool };
