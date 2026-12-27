import type { E2EConfig } from 'e2e';
import { web } from '@e2e-dev/web';

export default {
  tests: 'tests/**/*.e2e.ts',
  targets: [{ name: 'web', engine: web({ app: { url: 'http://localhost:3000' } }) }],
} satisfies E2EConfig;
