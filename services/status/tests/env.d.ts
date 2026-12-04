// The binding only the tests have: the migrations of the database, applied
// before each file (tests/setup.js).
declare namespace Cloudflare {
    interface Env {
        TEST_MIGRATIONS: import("cloudflare:test").D1Migration[];
    }
}
