import { defineConfig } from 'astro/config';
import sitemap from '@astrojs/sitemap';
import tailwindcss from '@tailwindcss/vite';

export default defineConfig({
  site: 'https://douyacai.cn',
  redirects: {
    '/resume/': '/about/',
    '/en/resume/': '/en/about/',
    '/medical/dialysis-fluid-education/': '/aigc/dialysis-fluid-education/',
    '/medical/edu-ep01-hyperphosphatemia/': '/aigc/edu-ep01-hyperphosphatemia/',
    '/medical/dialysis-day-checkin/': '/aigc/dialysis-day-checkin/',
    '/medical/renal-anemia-explainer/': '/aigc/renal-anemia-explainer/',
    '/en/medical/dialysis-fluid-education/': '/en/aigc/dialysis-fluid-education/',
    '/en/medical/edu-ep01-hyperphosphatemia/': '/en/aigc/edu-ep01-hyperphosphatemia/',
    '/en/medical/dialysis-day-checkin/': '/en/aigc/dialysis-day-checkin/',
    '/en/medical/renal-anemia-explainer/': '/en/aigc/renal-anemia-explainer/',
  },
  integrations: [sitemap()],
  vite: {
    plugins: [tailwindcss()],
  },
});
