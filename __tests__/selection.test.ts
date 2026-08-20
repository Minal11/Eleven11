import {affirmationForHour, resolvedPool, selectAffirmations} from '../src/services/selection';
import {Affirmation} from '../src/models/types';

const items: Affirmation[] = [
  {id: 'd1', text: 'Default one', isDefault: true, isFavorite: false, createdAt: '2020-01-01'},
  {id: 'd2', text: 'Default two', isDefault: true, isFavorite: false, createdAt: '2020-01-01'},
  {id: 'm1', text: 'Mine one', isDefault: false, isFavorite: true, createdAt: '2020-01-02'},
];

describe('selection', () => {
  it('resolves mine to defaults when empty', () => {
    const pool = resolvedPool(items.filter(item => item.isDefault), 'mine');
    expect(pool.every(item => item.isDefault)).toBe(true);
    expect(pool.length).toBeGreaterThan(0);
  });

  it('avoids immediate repeats when selecting more than the pool', () => {
    const selected = selectAffirmations(5, items, 'both');
    expect(selected).toHaveLength(5);
    for (let i = 1; i < selected.length; i += 1) {
      expect(selected[i].id).not.toBe(selected[i - 1].id);
    }
  });

  it('keeps the same hourly affirmation for a given day seed', () => {
    const date = new Date('2026-08-20T15:30:00');
    const first = affirmationForHour(date, items);
    const second = affirmationForHour(date, items);
    expect(first.id).toBe(second.id);
  });
});
