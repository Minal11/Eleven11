import {Affirmation} from '../models/types';

const texts = [
  'I trust that beautiful things are unfolding for me.',
  'I am worthy of the life I am creating.',
  'I move through this day with quiet confidence.',
  'Gratitude fills the spaces of my life.',
  'Abundance finds me in expected and unexpected ways.',
  'I am calm, grounded, and at peace.',
  'I am capable of more than I yet know.',
  'My work is meaningful, and I show up with purpose.',
  'I believe in myself, even on the quieter days.',
  'Happiness meets me in small, ordinary moments.',
  'I am growing in ways I cannot always see.',
  'I welcome today with an open and hopeful heart.',
  'I am enough, just as I am.',
  'I choose thoughts that support the life I want.',
  'I attract opportunities that are aligned with me.',
  'I release what I cannot control and return to the present.',
  'My presence is a gift to every room I enter.',
  'I am becoming the woman I am meant to be.',
  'Success unfolds for me at the right time.',
  'I speak to myself with kindness and respect.',
  'I have everything I need to take the next step.',
  'Peace is available to me in this moment.',
  'I am proud of how far I have already come.',
  'I allow good things to come easily.',
  'My mind is clear, and my heart is open.',
  'I am resilient, graceful, and strong.',
  'Today I choose joy, even in simple ways.',
  'I trust my timing, my path, and my becoming.',
  'I am surrounded by possibility.',
  'I deserve rest, softness, and beautiful beginnings.',
];

export const PLACEHOLDER_AFFIRMATION =
  'I trust that beautiful things are unfolding for me.';

export function createDefaultAffirmations(): Affirmation[] {
  return texts.map((text, index) => ({
    id: `default-${String(index + 1).padStart(2, '0')}`,
    text,
    isDefault: true,
    isFavorite: false,
    createdAt: new Date(0).toISOString(),
  }));
}
