import test from 'node:test';
import assert from 'node:assert/strict';
import {
  bilibiliEmbedUrl,
  bilibiliWatchUrl,
  extractBilibiliBv,
  isAllowedPlayerSrc,
  listPlayableVideos,
  safeDouyinUrl,
  safeXiaohongshuUrl,
  workPlayerSrc,
} from '../src/utils/video.ts';

test('作品里可以只填 BV 号或从 B 站链接提取 BV 号', () => {
  assert.equal(extractBilibiliBv('BV1xx411c7mD'), 'BV1xx411c7mD');
  assert.equal(extractBilibiliBv('https://www.bilibili.com/video/BV1xx411c7mD'), 'BV1xx411c7mD');
  assert.equal(extractBilibiliBv('not-a-bv'), '');
});

test('合法 BV 号会生成 B 站播放器和观看地址', () => {
  assert.equal(
    bilibiliEmbedUrl('BV1xx411c7mD'),
    'https://player.bilibili.com/player.html?bvid=BV1xx411c7mD&autoplay=0&danmaku=0',
  );
  assert.equal(
    bilibiliEmbedUrl('BV1xx411c7mD', 'https://player.bilibili.com/player.html'),
    'https://player.bilibili.com/player.html?bvid=BV1xx411c7mD&autoplay=0&danmaku=0',
  );
  assert.equal(bilibiliWatchUrl('BV1xx411c7mD'), 'https://www.bilibili.com/video/BV1xx411c7mD');
  assert.equal(bilibiliEmbedUrl('bad'), '');
});

test('抖音和小红书只接受对应平台的 https 跳转地址', () => {
  assert.equal(safeDouyinUrl('https://v.douyin.com/abcd/'), 'https://v.douyin.com/abcd/');
  assert.equal(safeDouyinUrl('https://evil.example/video'), '');
  assert.equal(safeDouyinUrl('http://v.douyin.com/abcd/'), '');
  assert.equal(safeXiaohongshuUrl('https://www.xiaohongshu.com/explore/123'), 'https://www.xiaohongshu.com/explore/123');
  assert.equal(safeXiaohongshuUrl('https://xhslink.com/abcd'), 'https://xhslink.com/abcd');
  assert.equal(safeXiaohongshuUrl('https://douyin.com/'), '');
});

test('有 BV 号时优先生成 B 站播放地址，否则回退本地视频', () => {
  assert.equal(
    workPlayerSrc({ bilibiliBv: 'BV1xx411c7mD', videoUrl: '/videos/demo.mp4' }),
    'https://player.bilibili.com/player.html?bvid=BV1xx411c7mD&autoplay=0&danmaku=0',
  );
  assert.equal(workPlayerSrc({ videoUrl: '/videos/demo.mp4' }), '/videos/demo.mp4');
  assert.equal(workPlayerSrc({}), '');
});

test('可播放视频按发布日期排列，并忽略没有片源的条目', () => {
  const videos = listPlayableVideos([
    { mediaType: 'video', bilibiliBv: 'BV1wxUBzSEVj', publishedAt: '2026-12-18' },
    { mediaType: 'document', publishedAt: '2026-12-20' },
    { mediaType: 'video', publishedAt: '2026-12-19' },
    { mediaType: 'video', bilibiliBv: 'BV1JHUpzTEkm', publishedAt: '2026-12-20' },
  ]);
  assert.deepEqual(
    videos.map((item) => item.bilibiliBv),
    ['BV1JHUpzTEkm', 'BV1wxUBzSEVj'],
  );
});

test('播放器只允许本站视频文件或 B 站官方播放器', () => {
  assert.equal(isAllowedPlayerSrc('/videos/demo.mp4', 'http://127.0.0.1:4321'), true);
  assert.equal(
    isAllowedPlayerSrc('https://player.bilibili.com/player.html?bvid=BV1xx411c7mD', 'http://127.0.0.1:4321'),
    true,
  );
  assert.equal(isAllowedPlayerSrc('https://example.com/embed', 'http://127.0.0.1:4321'), false);
});
