import test from 'node:test';
import assert from 'node:assert/strict';
import { hasHeroCover, heroWindowIndexes, localDayNumber } from '../src/utils/heroCarousel.ts';

test('通用占位封面不进入首页轮播池', () => {
  assert.equal(hasHeroCover('/images/works/crrt-calculator.webp'), true);
  assert.equal(hasHeroCover('/images/cover-handout.svg'), false);
  assert.equal(hasHeroCover('/images/cover-app.svg'), false);
});

test('同一天的轮播窗口保持不变，跨天后整组替换', () => {
  const day = localDayNumber(new Date('2026-12-20T08:00:00'));
  const nextDay = localDayNumber(new Date('2026-12-21T08:00:00'));
  const today = heroWindowIndexes(23, 6, day);
  const tomorrow = heroWindowIndexes(23, 6, nextDay);
  assert.deepEqual(today, heroWindowIndexes(23, 6, day));
  assert.equal(today.length, 6);
  assert.equal(new Set(today).size, 6);
  assert.notDeepEqual(today, tomorrow);
  assert.equal(tomorrow[0], (today[0] + 6) % 23);
});

test('作品池不超过窗口时展示全部真实封面', () => {
  assert.deepEqual(heroWindowIndexes(4, 6, 12), [0, 1, 2, 3]);
  assert.deepEqual(heroWindowIndexes(0, 6, 12), []);
});
