import { test, expect } from 'e2e';
import { label } from '../../ui/button.ts';

test('the button says Buy', async () => {
  expect(label).toBe('Buy');
});
