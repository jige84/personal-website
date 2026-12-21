import gsap from 'gsap';
import { ScrollTrigger } from 'gsap/ScrollTrigger';
import { heroWindowIndexes } from '../utils/heroCarousel';

function reduceMotion(): boolean {
  return window.matchMedia('(prefers-reduced-motion: reduce)').matches;
}

function markMotionReady(): void {
  if (!reduceMotion()) {
    document.documentElement.classList.add('motion-ready');
  }
}

function revealAll(nodes: NodeListOf<HTMLElement> | HTMLElement[]): void {
  nodes.forEach((node) => node.classList.add('is-in'));
}

function bindReveal(nodes: NodeListOf<HTMLElement>): void {
  gsap.registerPlugin(ScrollTrigger);
  nodes.forEach((node) => {
    ScrollTrigger.create({
      trigger: node,
      start: 'top 88%',
      once: true,
      onEnter: () => node.classList.add('is-in'),
    });
  });
  window.setTimeout(() => revealAll(nodes), 1800);
}

function bindHeroCarousel(stage: HTMLElement, animate: boolean): void {
  const pool = [...stage.querySelectorAll<HTMLElement>('[data-hero-slide]')];
  const dots = [...stage.querySelectorAll<HTMLButtonElement>('[data-hero-dot]')];
  const captionNo = stage.querySelector<HTMLElement>('[data-hero-caption-no]');
  const captionTitle = stage.querySelector<HTMLElement>('[data-hero-caption-title]');
  if (pool.length === 0) return;

  const windowIndexes = (stage.dataset.heroWindow || heroWindowIndexes(pool.length).join(','))
    .split(',')
    .map((value) => Number(value))
    .filter((value) => Number.isInteger(value) && value >= 0 && value < pool.length);
  const slides = (windowIndexes.length > 0 ? windowIndexes : pool.map((_, poolIndex) => poolIndex)).map((poolIndex) => pool[poolIndex]);
  let index = 0;
  let timer = 0;
  const countLabel = String(slides.length).padStart(2, '0');

  const mediaOf = (slide: HTMLElement) => slide.querySelector<HTMLElement>('img, .type-cover');

  const paint = (next: number) => {
    const incoming = slides[next];
    if (!incoming) return;

    pool.forEach((slide) => {
      const active = slide === incoming;
      slide.classList.toggle('is-active', active);
      slide.toggleAttribute('aria-hidden', !active);
      if (active) slide.removeAttribute('tabindex');
      else slide.setAttribute('tabindex', '-1');
    });
    dots.forEach((dot, dotIndex) => {
      dot.classList.toggle('is-active', dotIndex === next);
      const slide = slides[dotIndex];
      if (slide) dot.setAttribute('aria-label', slide.getAttribute('aria-label') || '');
    });
    if (captionNo) captionNo.textContent = `${String(next + 1).padStart(2, '0')} / ${countLabel}`;
    if (captionTitle) captionTitle.textContent = incoming.getAttribute('aria-label') || incoming.querySelector('img')?.getAttribute('alt') || '';

    const media = mediaOf(incoming);
    if (animate && media) {
      gsap.fromTo(media, { scale: 1.12 }, { scale: 1, duration: 5.2, ease: 'none' });
    }
    index = next;
  };

  const show = (next: number) => {
    if (next === index) return;
    paint(next);
  };

  const start = () => {
    window.clearInterval(timer);
    if (slides.length < 2) return;
    timer = window.setInterval(() => {
      show((index + 1) % slides.length);
    }, 4200);
  };

  paint(0);

  dots.forEach((dot, dotIndex) => {
    dot.addEventListener('click', (event) => {
      event.preventDefault();
      event.stopPropagation();
      show(dotIndex);
      start();
    });
  });

  start();

  if (slides.length < 2) return;

  const swipeThreshold = 40;
  let startX = 0;
  let startY = 0;
  let swiped = false;

  stage.addEventListener(
    'touchstart',
    (event) => {
      const touch = event.changedTouches[0];
      if (!touch) return;
      startX = touch.clientX;
      startY = touch.clientY;
      swiped = false;
    },
    { passive: true },
  );

  stage.addEventListener(
    'touchend',
    (event) => {
      const touch = event.changedTouches[0];
      if (!touch) return;
      const dx = touch.clientX - startX;
      const dy = touch.clientY - startY;
      if (Math.abs(dx) < swipeThreshold || Math.abs(dx) <= Math.abs(dy)) return;
      swiped = true;
      const next = dx < 0 ? (index + 1) % slides.length : (index - 1 + slides.length) % slides.length;
      show(next);
      start();
    },
    { passive: true },
  );

  stage.addEventListener(
    'click',
    (event) => {
      if (!swiped) return;
      event.preventDefault();
      event.stopPropagation();
      swiped = false;
    },
    true,
  );
}

export function initReveal(): void {
  const nodes = document.querySelectorAll<HTMLElement>('[data-reveal]');
  if (reduceMotion()) {
    revealAll(nodes);
    return;
  }

  markMotionReady();
  bindReveal(nodes);
}

function bindFeaturedNav(featured: HTMLElement, track: HTMLElement): void {
  const prev = featured.querySelector<HTMLButtonElement>('[data-featured-prev]');
  const next = featured.querySelector<HTMLButtonElement>('[data-featured-next]');
  const pageLabel = featured.querySelector<HTMLElement>('[data-featured-page]');
  const slides = [...track.querySelectorAll<HTMLElement>('.featured-slide')];
  if (slides.length === 0) return;

  const pinnedTrigger = () => {
    if (!track.classList.contains('is-pinned')) return undefined;
    return ScrollTrigger.getAll().find((trigger) => trigger.trigger === featured && Boolean(trigger.pin));
  };

  const currentIndex = () => {
    const trigger = pinnedTrigger();
    if (trigger && track.classList.contains('is-pinned')) {
      return Math.round(trigger.progress * Math.max(slides.length - 1, 0));
    }
    const first = slides[0];
    const step = first ? first.offsetWidth + 22 : track.clientWidth;
    return Math.round(track.scrollLeft / Math.max(step, 1));
  };

  const syncButtons = () => {
    const index = currentIndex();
    if (prev) prev.disabled = index <= 0;
    if (next) next.disabled = index >= slides.length - 1;
    if (pageLabel) {
      pageLabel.textContent = `${String(index + 1).padStart(2, '0')} / ${String(slides.length).padStart(2, '0')}`;
    }
  };

  const go = (direction: number) => {
    const nextIndex = Math.min(slides.length - 1, Math.max(0, currentIndex() + direction));
    const trigger = pinnedTrigger();
    if (trigger && track.classList.contains('is-pinned')) {
      const span = Math.max(slides.length - 1, 1);
      const top = trigger.start + ((trigger.end - trigger.start) * nextIndex) / span;
      window.scrollTo({ top, behavior: reduceMotion() ? 'auto' : 'smooth' });
      window.setTimeout(syncButtons, reduceMotion() ? 0 : 360);
      return;
    }
    const slide = slides[nextIndex];
    const left = slide.offsetLeft - slides[0].offsetLeft;
    track.scrollTo({ left, behavior: reduceMotion() ? 'auto' : 'smooth' });
    window.setTimeout(syncButtons, reduceMotion() ? 0 : 360);
  };

  prev?.addEventListener('click', () => go(-1));
  next?.addEventListener('click', () => go(1));
  track.addEventListener('scroll', syncButtons, { passive: true });
  window.addEventListener('scroll', syncButtons, { passive: true });
  window.addEventListener('resize', syncButtons);
  syncButtons();
}

export function initHomeMotion(): void {
  const hero = document.querySelector<HTMLElement>('[data-hero]');
  const stage = document.querySelector<HTMLElement>('[data-hero-stage]');
  const collections = document.querySelectorAll<HTMLElement>('[data-collection]');
  const featured = document.querySelector<HTMLElement>('[data-featured]');
  const track = document.querySelector<HTMLElement>('[data-featured-track]');
  const revealNodes = document.querySelectorAll<HTMLElement>('[data-reveal]');

  if (reduceMotion()) {
    revealAll(revealNodes);
    if (stage) bindHeroCarousel(stage, false);
    if (featured && track) bindFeaturedNav(featured, track);
    return;
  }

  markMotionReady();
  gsap.registerPlugin(ScrollTrigger);

  const lines = hero?.querySelectorAll<HTMLElement>('.hero-line > span') ?? [];
  const fadeBits = hero?.querySelectorAll<HTMLElement>('[data-hero-fade]') ?? [];

  gsap.from(lines, { yPercent: 110, duration: 0.9, stagger: 0.1, ease: 'power3.out', delay: 0.05 });
  gsap.from(fadeBits, { autoAlpha: 0, y: 16, duration: 0.7, stagger: 0.08, delay: 0.28, ease: 'power3.out' });

  if (stage) bindHeroCarousel(stage, true);

  collections.forEach((card, index) => {
    gsap.from(card, {
      autoAlpha: 0,
      y: 40,
      duration: 0.8,
      delay: index * 0.08,
      ease: 'power3.out',
      scrollTrigger: {
        trigger: card,
        start: 'top 86%',
        once: true,
      },
    });
  });
  window.setTimeout(() => {
    collections.forEach((card) => {
      gsap.set(card, { autoAlpha: 1, y: 0 });
    });
  }, 2200);

  if (featured && track) bindFeaturedNav(featured, track);

  bindReveal(revealNodes);
  bindHomeLayoutMotion(hero, stage, featured, track);
}

function bindHomeLayoutMotion(
  hero: HTMLElement | null,
  stage: HTMLElement | null,
  featured: HTMLElement | null,
  track: HTMLElement | null,
): void {
  const desktopQuery = window.matchMedia('(min-width: 980px)');
  let heroTween: gsap.core.Tween | undefined;
  let featuredTween: gsap.core.Tween | undefined;

  const clearHeroParallax = () => {
    heroTween?.scrollTrigger?.kill();
    heroTween?.kill();
    heroTween = undefined;
    if (stage) gsap.set(stage, { clearProps: 'transform,opacity,visibility' });
  };

  const clearFeaturedPin = () => {
    featuredTween?.scrollTrigger?.kill();
    featuredTween?.kill();
    featuredTween = undefined;
    if (!track) return;
    track.classList.remove('is-pinned');
    gsap.set(track, { clearProps: 'transform' });
  };

  const applyLayoutMotion = () => {
    clearHeroParallax();
    clearFeaturedPin();

    if (desktopQuery.matches) {
      if (hero && stage) {
        heroTween = gsap.to(stage, {
          y: 36,
          autoAlpha: 0.72,
          ease: 'none',
          scrollTrigger: {
            trigger: hero,
            start: 'top top',
            end: 'bottom top',
            scrub: true,
          },
        });
      }

      if (featured && track) {
        track.classList.add('is-pinned');
        const getDistance = () => Math.max(0, track.scrollWidth - window.innerWidth);
        featuredTween = gsap.to(track, {
          x: () => -getDistance(),
          ease: 'none',
          scrollTrigger: {
            trigger: featured,
            start: 'top top',
            end: () => `+=${getDistance() + window.innerHeight * 0.35}`,
            pin: true,
            scrub: 1,
            invalidateOnRefresh: true,
          },
        });
      }
    }

    ScrollTrigger.refresh();
  };

  applyLayoutMotion();
  desktopQuery.addEventListener('change', applyLayoutMotion);
}
