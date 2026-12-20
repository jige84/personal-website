const GENERIC_COVER = /\/images\/cover-(handout|app|aigc|video)\.svg$/;

export const HERO_WINDOW_SIZE = 6;

export function hasHeroCover(cover: string): boolean {
  return Boolean(cover) && !GENERIC_COVER.test(cover);
}

export function localDayNumber(date = new Date()): number {
  return Math.floor(Date.UTC(date.getFullYear(), date.getMonth(), date.getDate()) / 86400000);
}

export function heroWindowIndexes(
  poolSize: number,
  windowSize = HERO_WINDOW_SIZE,
  dayNumber = localDayNumber(),
): number[] {
  if (poolSize <= 0) return [];
  const size = Math.min(windowSize, poolSize);
  const start = poolSize <= windowSize ? 0 : (((dayNumber * windowSize) % poolSize) + poolSize) % poolSize;
  return Array.from({ length: size }, (_, index) => (start + index) % poolSize);
}
