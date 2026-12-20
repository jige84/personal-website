import test from 'node:test';
import assert from 'node:assert/strict';
import { mkdtempSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { parseWorkMarkdown, stringifyWorkMarkdown } from '../server/lib/frontmatter.mjs';
import { collectPublishIssues } from '../server/lib/compliance.mjs';
import { saveUpload } from '../server/lib/upload.mjs';
import { readWork, saveWork } from '../server/lib/works-store.mjs';
import { normalizeVideoFields } from '../server/lib/video.mjs';

const sample = `---
slug: dialysis-fluid-education
title: 透析患者控水宣教短片
titleEn: Fluid Control Education Film
category: medical
subCategory: videos
kind: resource
description: 面向患者与家属的宣教短片。
descriptionEn: Public education film.
cover: /images/works/dialysis-fluid-education.webp
tags: [血液透析, 宣教]
year: 2026
featured: true
status: published
aiGenerated: true
audience: public
allowDownload: false
source: 个人宣教短片成片。
copyright: 个人作品。
mediaType: video
videoUrl: /videos/dialysis-fluid-education.mp4
placeholder: false
createdAt: "2026-12-01"
publishedAt: "2026-12-18"
---

短片说明。
`;

test('作品 Markdown 可以往返解析', () => {
  const parsed = parseWorkMarkdown(sample);
  assert.equal(parsed.data.slug, 'dialysis-fluid-education');
  assert.deepEqual(parsed.data.tags, ['血液透析', '宣教']);
  const again = parseWorkMarkdown(stringifyWorkMarkdown(parsed.data, parsed.body));
  assert.equal(again.data.title, parsed.data.title);
  assert.equal(again.body, parsed.body);
});

test('发布核对会拦截医院名称和指南原文下载', () => {
  const issues = collectPublishIssues({
    title: '示例',
    description: '示例医院讲义',
    source: '整理',
    copyright: '个人',
    cover: '/a.webp',
    audience: 'professional',
    aiGenerated: false,
    tags: ['指南'],
    allowDownload: true,
    fileUrl: '/a.pdf',
    category: 'medical',
    mediaType: 'document',
    body: '正文',
  });
  assert.equal(issues.some((item) => item.includes('医院')), true);
  assert.equal(issues.some((item) => item.includes('原文下载')), true);
  assert.equal(issues.some((item) => item.includes('医学文档不提供下载')), true);
});

test('未确认合规时不能发布作品', () => {
  const root = mkdtempSync(join(tmpdir(), 'admin-works-'));
  mkdirSync(join(root, 'src/content/works'), { recursive: true });
  writeFileSync(join(root, 'src/content/works/dialysis-fluid-education.md'), sample);
  assert.throws(() => saveWork(root, { ...parseWorkMarkdown(sample).data, body: '短片说明。', status: 'published' }), /C1–C7/);
  const saved = saveWork(root, {
    ...parseWorkMarkdown(sample).data,
    body: '短片说明已更新。',
    status: 'published',
    complianceConfirmed: true,
  });
  assert.equal(saved.body, '短片说明已更新。');
  assert.equal(readWork(root, 'dialysis-fluid-education').title.includes('透析'), true);
});

test('上传接口拒绝路径穿越并允许按原路径替换视频', () => {
  const root = mkdtempSync(join(tmpdir(), 'admin-upload-'));
  mkdirSync(join(root, 'public/videos'), { recursive: true });
  assert.throws(() => saveUpload(root, { filename: 'a.mp4', buffer: Buffer.from('video') }, {
    kind: 'video',
    slug: 'dialysis-fluid-education',
    replacePath: '/../secret.mp4',
  }), /替换路径无效|路径超出/);
  const saved = saveUpload(root, { filename: 'replace.mp4', buffer: Buffer.from('new-video') }, {
    kind: 'video',
    slug: 'dialysis-fluid-education',
    replacePath: '/videos/dialysis-fluid-education.mp4',
  });
  assert.equal(saved.url, '/videos/dialysis-fluid-education.mp4');
  assert.equal(readFileSync(join(root, 'public/videos/dialysis-fluid-education.mp4'), 'utf8'), 'new-video');
});

test('保存作品时只保留 BV 号和合法平台跳转链接', () => {
  assert.deepEqual(normalizeVideoFields({
    bilibiliBv: 'https://www.bilibili.com/video/BV1xx411c7mD',
    douyinUrl: 'https://v.douyin.com/abcd/',
    xiaohongshuUrl: 'https://www.xiaohongshu.com/explore/123',
  }), {
    bilibiliBv: 'BV1xx411c7mD',
    douyinUrl: 'https://v.douyin.com/abcd/',
    xiaohongshuUrl: 'https://www.xiaohongshu.com/explore/123',
  });
  assert.throws(() => normalizeVideoFields({ bilibiliBv: 'bad-id' }), /BV 号/);
  assert.throws(() => normalizeVideoFields({ douyinUrl: 'https://example.com/video' }), /抖音链接/);
});

test('作品可以保存 B 站 BV 号', () => {
  const root = mkdtempSync(join(tmpdir(), 'admin-bv-'));
  mkdirSync(join(root, 'src/content/works'), { recursive: true });
  writeFileSync(join(root, 'src/content/works/dialysis-fluid-education.md'), sample);
  const saved = saveWork(root, {
    ...parseWorkMarkdown(sample).data,
    body: '短片说明。',
    status: 'draft',
    bilibiliBv: 'BV1xx411c7mD',
    douyinUrl: 'https://v.douyin.com/abcd/',
  });
  assert.equal(saved.bilibiliBv, 'BV1xx411c7mD');
  assert.equal(saved.douyinUrl, 'https://v.douyin.com/abcd/');
  assert.equal(readWork(root, 'dialysis-fluid-education').bilibiliBv, 'BV1xx411c7mD');
});
