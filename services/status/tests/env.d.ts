// The binding only the tests have: the migrations of the database, applied
// before each file (tests/setup.ts), and the contract of the workflow that
// sends the configuration (tests/contract.test.ts).
declare namespace Cloudflare {
    interface Env {
        TEST_MIGRATIONS: import("cloudflare:test").D1Migration[];
        CONTRACT_SITES_WORKFLOW: string;
        MODEL_STALENESS: string;
    }
}
