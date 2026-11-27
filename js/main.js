/* ISTAK — exhibition interactions */
(() => {
  'use strict';
  const D = window.ISTAK;
  const $ = (s, c = document) => c.querySelector(s);
  const $$ = (s, c = document) => Array.from(c.querySelectorAll(s));
  const reduced = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  const finePointer = window.matchMedia('(hover: hover) and (pointer: fine)').matches;
  const fmt = (n) => n.toLocaleString('en-US') + ' ֏';
  const roman = ['I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX', 'X', 'XI', 'XII'];

  gsap.registerPlugin(ScrollTrigger, SplitText);
  gsap.defaults({ ease: 'expo.out', duration: 1.2 });

  /* ---------------------------------------------------------
     Render content from data
  --------------------------------------------------------- */
  const products = {};
  let catNo = 0;
  const track = $('.collection__track');
  D.families.forEach((fam, fi) => {
    const media = fam.video
      ? `<video src="${fam.video}" muted loop playsinline preload="none" data-autoplay></video>`
      : `<img src="${fam.image || fam.products[0].img}" alt="" loading="lazy" />`;
    const famEl = document.createElement('div');
    famEl.className = 'cpanel fam';
    famEl.innerHTML = `
      <div class="fam__media">${fam.video || fam.image ? media : ''}</div>
      <div class="fam__in">
        <span class="fam__no mono">Room ${roman[fi]} — ${fam.products.length} works</span>
        <h3 class="fam__name">${fam.name}</h3>
        <p class="fam__medium mono">Medium: ${fam.medium}</p>
        <p class="fam__intro">${fam.intro}</p>
      </div>`;
    if (!fam.video && !fam.image) famEl.querySelector('.fam__media').innerHTML = `<img src="media/p-gin-arch.webp" alt="" loading="lazy" />`;
    track.appendChild(famEl);

    const row = document.createElement('div');
    row.className = 'work-row';
    fam.products.forEach((p) => {
      catNo++;
      p.cat = `Cat. ${String(catNo).padStart(2, '0')}`;
      p.family = fam.name;
      products[p.id] = p;
      const min = Math.min(...p.sizes.map((s) => s[1]));
      const w = document.createElement('article');
      w.className = 'work';
      w.innerHTML = `
        <div class="work__niche" data-open="${p.id}" data-cursor="View" role="button" tabindex="0" aria-label="${p.name} — details">
          <img class="work__img" src="${p.img}" alt="${p.name}, ${fam.name}" loading="lazy" />
        </div>
        <div class="work__label">
          <span class="work__cat mono">${String(catNo).padStart(2, '0')}</span>
          <span class="work__name">${p.name}</span>
          <span class="work__abv mono">${p.abv}%</span>
          <span class="work__meta mono"><span>${p.sizes.map((s) => s[0]).join(' · ')}</span><span>from ${fmt(min)}</span></span>
        </div>`;
      row.appendChild(w);
    });
    track.appendChild(row);
  });
  const end = document.createElement('div');
  end.className = 'cpanel collection__end';
  track.appendChild(end);
  D.edition.cat = 'Limited edition';
  D.edition.family = '202 Dry Gin';
  products[D.edition.id] = D.edition;

  const clist = $('.clist');
  D.cocktails.forEach((c, i) => {
    const li = document.createElement('li');
    li.className = 'crow';
    li.dataset.img = c.img;
    li.innerHTML = `
      <button class="crow__btn" aria-expanded="false">
        <span class="crow__no mono">${String(i + 1).padStart(2, '0')}</span>
        <span><span class="crow__name">${c.name}</span></span>
        <span class="crow__base mono">${c.base}</span>
        <span class="crow__plus" aria-hidden="true"></span>
      </button>
      <div class="crow__panel">
        <div class="crow__inner">
          <ul class="crow__specs">${c.items.map((it) => `<li><span>${it[0]}</span><span>${it[1]}</span></li>`).join('')}</ul>
          <p class="crow__method"><b>Method</b>${c.method}<span class="crow__note">${c.note}.</span></p>
          <img src="${c.img}" alt="${c.name} cocktail" loading="lazy" />
        </div>
      </div>`;
    clist.appendChild(li);
  });

  // Hours + clock (Yerevan)
  const hoursEl = $('.js-hours');
  const dayIdx = () => {
    const wd = new Intl.DateTimeFormat('en-US', { timeZone: 'Asia/Yerevan', weekday: 'short' }).format(new Date());
    return ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'].indexOf(wd);
  };
  const hourRow = (d) => (d >= 1 && d <= 4 ? 0 : d === 5 ? 1 : d === 6 ? 2 : 3);
  D.contact.hours.forEach((h, i) => {
    hoursEl.insertAdjacentHTML('beforeend', `<dt data-r="${i}">${h[0]}</dt><dd data-r="${i}">${h[1]}</dd>`);
  });
  const tick = () => {
    const now = new Date();
    const t = new Intl.DateTimeFormat('en-GB', { timeZone: 'Asia/Yerevan', hour: '2-digit', minute: '2-digit', hour12: false }).format(now);
    $$('.js-clock').forEach((el) => (el.textContent = t));
    const r = hourRow(dayIdx());
    $$('[data-r]', hoursEl).forEach((el) => el.classList.toggle('is-today', +el.dataset.r === r));
    const [o, c] = D.contact.hours[r][1].split(' — ');
    const open = t >= o && t < c;
    $('.js-open').textContent = open ? `● Open now — until ${c}` : `○ Closed — opens ${o}`;
  };
  tick();
  setInterval(tick, 20000);

  /* ---------------------------------------------------------
     Smooth scroll
  --------------------------------------------------------- */
  let lenis = null;
  if (!reduced && window.Lenis) {
    lenis = new Lenis({ lerp: 0.085, wheelMultiplier: 1, smoothWheel: true });
    lenis.on('scroll', ScrollTrigger.update);
    gsap.ticker.add((t) => lenis.raf(t * 1000));
    gsap.ticker.lagSmoothing(0);
    lenis.stop();
  }
  const scrollTo = (target) => {
    if (lenis) lenis.scrollTo(target, { duration: 1.8, easing: (t) => 1 - Math.pow(1 - t, 4) });
    else (typeof target === 'number' ? window.scrollTo(0, target) : $(target)?.scrollIntoView());
  };
  $$('a[href^="#"]').forEach((a) =>
    a.addEventListener('click', (e) => {
      const id = a.getAttribute('href');
      if (id.length < 2 || !$(id)) return;
      e.preventDefault();
      if (document.body.classList.contains('menu-open')) toggleMenu(false);
      scrollTo(id === '#top' ? 0 : id);
    })
  );

  /* ---------------------------------------------------------
     Cursor + magnetic
  --------------------------------------------------------- */
  const cursor = $('.cursor');
  const label = $('.cursor__label');
  const mouse = { x: innerWidth / 2, y: innerHeight / 2 };
  if (finePointer && !reduced) {
    document.documentElement.classList.add('has-cursor');
    const dot = $('.cursor__dot');
    const ring = $('.cursor__ring');
    const pos = { x: mouse.x, y: mouse.y };
    window.addEventListener('pointermove', (e) => {
      mouse.x = e.clientX; mouse.y = e.clientY;
      gsap.set(dot, { x: mouse.x, y: mouse.y });
    });
    gsap.ticker.add(() => {
      pos.x += (mouse.x - pos.x) * 0.16;
      pos.y += (mouse.y - pos.y) * 0.16;
      gsap.set(ring, { x: pos.x, y: pos.y });
    });
    document.addEventListener('pointerover', (e) => {
      const t = e.target.closest('[data-cursor], a, button, [role="button"]');
      if (!t) { cursor.classList.remove('is-hover', 'is-label'); return; }
      const l = t.dataset.cursor;
      if (l) { label.textContent = l; cursor.classList.add('is-label'); cursor.classList.remove('is-hover'); }
      else { cursor.classList.add('is-hover'); cursor.classList.remove('is-label'); }
    });

    $$('[data-magnetic]').forEach((el) => {
      const xTo = gsap.quickTo(el, 'x', { duration: 0.8, ease: 'elastic.out(1, 0.4)' });
      const yTo = gsap.quickTo(el, 'y', { duration: 0.8, ease: 'elastic.out(1, 0.4)' });
      el.addEventListener('pointermove', (e) => {
        const r = el.getBoundingClientRect();
        xTo((e.clientX - (r.left + r.width / 2)) * 0.3);
        yTo((e.clientY - (r.top + r.height / 2)) * 0.4);
      });
      el.addEventListener('pointerleave', () => { xTo(0); yTo(0); });
    });
  }

  /* ---------------------------------------------------------
     Hero — the film, then hung on the wall
  --------------------------------------------------------- */
  const heroVideo = $('.hero__video');
  function layoutHero() {}
  // open on the juniper shot (richer and darker than the steel lid the film starts with)
  const HERO_START = 6.2;
  const seekStart = () => { if (heroVideo.currentTime < HERO_START) heroVideo.currentTime = HERO_START; };
  if (heroVideo.readyState >= 1) seekStart(); else heroVideo.addEventListener('loadedmetadata', seekStart, { once: true });
  // keep the film running whenever it can be seen (browsers pause muted video in background tabs)
  let heroSeen = true;
  const heroPlay = () => { if (heroSeen && window.__istakEntered && !document.hidden && heroVideo.paused) heroVideo.play().catch(() => {}); };
  new IntersectionObserver(([e]) => { heroSeen = e.isIntersecting; heroSeen ? heroPlay() : heroVideo.pause(); }).observe($('.hero'));
  document.addEventListener('visibilitychange', heroPlay);
  heroVideo.addEventListener('pause', () => setTimeout(heroPlay, 300));

  function buildHero() {
    if (reduced) return;
    const mobile = () => innerWidth < 720;
    // end state: a framed work on the bone wall (top right bottom left, in % of the viewport)
    const frameEnd = () => (mobile() ? 'inset(16% 8% 34% 8%)' : 'inset(14% 20% 22% 20%)');
    gsap.timeline({
      defaults: { ease: 'none' },
      scrollTrigger: { trigger: '.hero', start: 'top top', end: 'bottom bottom', scrub: 0.8, invalidateOnRefresh: true },
    })
      .to('.hero__center', { yPercent: -12, autoAlpha: 0, duration: 0.3, ease: 'power1.in' }, 0)
      .to(['.hero__top', '.hero__bottom'], { autoAlpha: 0, duration: 0.2 }, 0)
      .fromTo('.hero__frame', { clipPath: 'inset(0% 0% 0% 0%)' }, { clipPath: frameEnd, duration: 0.7, ease: 'power2.inOut' }, 0.15)
      .fromTo(heroVideo, { scale: 1.08 }, { scale: 1.0, duration: 0.7, ease: 'power2.inOut' }, 0.15)
      .to('.hero__shade', { opacity: 0.35, duration: 0.5 }, 0.2)
      .fromTo('.hero__placard', { autoAlpha: 0, y: 16 }, { autoAlpha: 1, y: 0, duration: 0.15, ease: 'power2.out' }, 0.78);
  }

  /* ---------------------------------------------------------
     Split text helpers
  --------------------------------------------------------- */
  const splitLineReveal = (els, { scroll = true, delay = 0, stagger = 0.08 } = {}) => {
    els.forEach((el) => {
      const s = SplitText.create(el, { type: 'lines', mask: 'lines', linesClass: 'ln' });
      gsap.set(s.lines, { yPercent: 108 });
      const anim = { yPercent: 0, duration: 1.5, stagger, delay, ease: 'expo.out' };
      if (scroll) anim.scrollTrigger = { trigger: el, start: 'top 88%' };
      el._reveal = gsap.to(s.lines, scroll ? anim : { ...anim, paused: true });
    });
  };

  /* ---------------------------------------------------------
     Scroll scenes
  --------------------------------------------------------- */
  function buildScenes() {
    // generic line reveals (everything except hero title, handled on enter)
    splitLineReveal($$('.split-lines').filter((el) => !el.closest('.hero') && !el.closest('.edition__over')));

    // word-by-word illumination
    $$('.js-words').forEach((el) => {
      const s = SplitText.create(el, { type: 'words', wordsClass: 'w' });
      if (reduced) return;
      gsap.to(s.words, {
        opacity: 1, ease: 'none', stagger: 0.05,
        scrollTrigger: { trigger: el, start: 'top 78%', end: 'bottom 45%', scrub: true },
      });
    });

    // image reveals
    $$('.reveal-img').forEach((fig) => {
      const img = $('img', fig);
      gsap.timeline({ scrollTrigger: { trigger: fig, start: 'top 85%' } })
        .from(fig, { clipPath: 'inset(100% 0% 0% 0%)', duration: 1.6, ease: 'expo.inOut' })
        .from(img, { scale: 1.35, duration: 2.2, ease: 'expo.out' }, 0.2);
    });

    // ---- 202 × Tigran: a scroll-driven stage — numeral, halo ring and bottle assemble, then the text follows
    (() => {
      const blk = $('.tigran'); if (!blk) return;
      const bottle = $('.tigran__bottle', blk), text = $('.tigran__text', blk);
      $('img', bottle).decode?.().catch(() => {});
      if (reduced) return;
      const rest = [$('.eyebrow', text), ...$$('p:not(.eyebrow)', text), $('.tigran__spec', text), $('.pill', text)];
      // simple: the bottle fades up out of the dark and settles, then the copy follows
      gsap.set(bottle, { autoAlpha: 0, y: 70, scale: 1.04 });
      gsap.set(rest, { autoAlpha: 0, y: 24 });
      gsap.timeline({ defaults: { ease: 'power3.out' }, scrollTrigger: { trigger: blk, start: 'top 70%', refreshPriority: -1 } })
        .to(bottle, { autoAlpha: 1, y: 0, scale: 1, duration: 1.6, ease: 'expo.out' }, 0)
        .to(rest, { autoAlpha: 1, y: 0, duration: 1, stagger: 0.09 }, 0.3);
    })();

    // tenets
    gsap.from('.tenet', { y: 60, autoAlpha: 0, stagger: 0.12, duration: 1.4, scrollTrigger: { trigger: '.tenets', start: 'top 85%' } });

    // ---- Process: sticky media + meter
    const pImgs = $$('.pimg');
    const meter = $('.process__meter-val');
    const meterObj = { v: 70 };
    let current = 0;
    // resting state: the first photo in place, the rest parked below the frame; decode them all up front so a swap never waits
    pImgs.forEach((p, i) => { gsap.set(p, { yPercent: i ? 100 : 0, zIndex: i ? 0 : 1 }); $('img', p).decode?.().catch(() => {}); });
    const showStep = (i) => {
      if (i === current) return;
      const next = pImgs[i], prev = pImgs[current];
      const dir = i > current ? 1 : -1;
      // the new photo slides in over the old one while its picture drifts the other way: movement only, no repaints
      next.style.zIndex = 2; prev.style.zIndex = 1;
      pImgs.forEach((p) => { if (p !== next && p !== prev) gsap.set(p, { zIndex: 0 }); });
      gsap.killTweensOf([next, $('img', next), prev, $('img', prev)]);
      gsap.fromTo(next, { yPercent: dir > 0 ? 100 : -100 }, { yPercent: 0, duration: 1.25, ease: 'expo.inOut', overwrite: true });
      gsap.fromTo($('img', next), { yPercent: dir > 0 ? -45 : 45, scale: 1.14 }, { yPercent: 0, scale: 1, duration: 1.25, ease: 'expo.inOut' });
      gsap.to($('img', prev), { yPercent: dir > 0 ? 18 : -18, duration: 1.25, ease: 'expo.inOut' });   // the old one parallaxes away
      current = i;
    };
    $$('.step').forEach((step, i) => {
      ScrollTrigger.create({
        trigger: step, start: 'top 55%', end: 'bottom 55%',
        onToggle: (self) => {
          step.classList.toggle('is-active', self.isActive);
          if (self.isActive) {
            showStep(i);
            gsap.to(meterObj, { v: +step.dataset.vol, duration: 1.6, ease: 'power3.out', onUpdate: () => (meter.textContent = Math.round(meterObj.v)) });
          }
        },
      });
    });

    // ---- Interlude: 3D bottle (the WebGL scene in bottle3d.js reads window.__bottle.p)
    const bsec = $('.bottle');
    if (bsec) {
      const state = (window.__bottle = window.__bottle || { p: 0 });
      const chaps = $$('.bchap', bsec);
      const ticks = $$('.bottle__ticks li', bsec);
      let ci = -1;
      const showChap = (i) => {
        if (i === ci) return;
        const prev = chaps[ci];
        const dir = i > ci ? 1 : -1;
        if (prev) {
          gsap.to($$('.bchap__no, .bchap__name, .bchap__txt, .pill', prev), {
            y: -40 * dir, autoAlpha: 0, duration: 0.5, stagger: 0.04, ease: 'power3.in', overwrite: true,
            onComplete: () => prev.classList.remove('is-on'),
          });
        }
        const next = chaps[i];
        next.classList.add('is-on');
        gsap.fromTo($$('.bchap__no, .bchap__name, .bchap__txt, .pill', next), { y: 60 * dir, autoAlpha: 0 },
          { y: 0, autoAlpha: 1, duration: 1.2, stagger: 0.06, delay: prev ? 0.35 : 0, ease: 'expo.out', overwrite: true });
        ticks.forEach((t, j) => t.classList.toggle('is-on', j === i));
        bsec.dataset.tone = ['botanical', 'mandarin', 'bar', 'christmas'][i];
        ci = i;
      };
      showChap(0);
      ScrollTrigger.create({
        trigger: bsec, start: 'top top', end: () => '+=' + innerHeight * 4, pin: '.bottle__pin', scrub: true,
        invalidateOnRefresh: true,
        onUpdate: (self) => {
          state.p = self.progress;
          showChap(Math.min(3, Math.floor(self.progress * 4)));
        },
      });
    }

    // ---- Marquee, velocity-driven
    const mq = $('.marquee__track');
    if (mq && !reduced) {
      const loop = gsap.to(mq, { xPercent: -50, ease: 'none', duration: 32, repeat: -1 });
      let dir = 1;
      ScrollTrigger.create({
        trigger: '.marquee', start: 'top bottom', end: 'bottom top',
        onUpdate: (self) => {
          if (self.direction !== dir) dir = self.direction;
          const v = gsap.utils.clamp(-6, 6, self.getVelocity() / 300);
          gsap.to(loop, { timeScale: dir * (1 + Math.abs(v)), duration: 0.3, overwrite: true });
          gsap.to(loop, { timeScale: dir, duration: 1.2, delay: 0.3 });
        },
      });
    }

    // ---- Collection
    const mm = gsap.matchMedia();
    mm.add('(min-width: 821px)', () => {
      const pin = $('.collection__pin');
      const dist = () => track.scrollWidth - innerWidth;
      const hTween = gsap.to(track, {
        x: () => -dist(), ease: 'none',
        scrollTrigger: {
          trigger: '.collection', start: 'top top', end: () => '+=' + dist(), pin, scrub: 0.8,
          invalidateOnRefresh: true, anticipatePin: 1,
          onUpdate: (self) => gsap.set('.collection__progress i', { scaleX: self.progress }),
        },
      });
      // inner parallax for family media + bottles
      $$('.fam__media > *').forEach((m) => {
        gsap.fromTo(m, { xPercent: -10 }, { xPercent: 10, ease: 'none', scrollTrigger: { trigger: m.parentElement, containerAnimation: hTween, start: 'left right', end: 'right left', scrub: true } });
      });
      $$('.work').forEach((w) => {
        gsap.from($('.work__niche', w), { yPercent: 14, rotate: 2.5, ease: 'none', scrollTrigger: { trigger: w, containerAnimation: hTween, start: 'left right', end: 'left 45%', scrub: true } });
      });
      return () => gsap.set(track, { clearProps: 'transform' });
    });

    // museum spotlight on niches
    $$('.work__niche').forEach((n) => {
      n.addEventListener('pointermove', (e) => {
        const r = n.getBoundingClientRect();
        n.style.setProperty('--mx', ((e.clientX - r.left) / r.width) * 100 + '%');
        n.style.setProperty('--my', ((e.clientY - r.top) / r.height) * 100 + '%');
      });
      n.addEventListener('pointerleave', () => { n.style.setProperty('--mx', '50%'); n.style.setProperty('--my', '30%'); });
    });

    // ---- Edition: walk into the frame
    const wall = $('.edition__wall');
    const main = $('.ef--main');
    // decode the wall's photos ahead of time so the zoom never waits on an image
    $$('.edition__wall img').forEach((im) => im.decode?.().catch(() => {}));
    if (!reduced) {
      const geo = () => {
        const vw = innerWidth, vh = $('.edition__pin').clientHeight;
        const l = main.offsetLeft, t = main.offsetTop, w = main.offsetWidth, h = main.offsetHeight;
        const s = Math.max(vw / w, vh / h) * 1.02;
        return { cx: l + w / 2, cy: t + h / 2, s, dx: vw / 2 - (l + w / 2), dy: vh / 2 - (t + h / 2) };
      };
      let g = geo();
      const etl = gsap.timeline({
        defaults: { ease: 'none' },
        scrollTrigger: {
          trigger: '.edition__pin', start: 'top top', end: '+=220%', pin: true, scrub: 0.5, invalidateOnRefresh: true,
          onRefreshInit: () => (g = geo()),
        },
      });
      etl.fromTo('.ef:not(.ef--main)', { y: (i) => [80, -40, 120, -60, 40][i] }, { y: (i) => [-260, -500, -160, -420, -300][i], duration: 0.6 }, 0)
        .to(wall, { transformOrigin: () => `${g.cx}px ${g.cy}px`, x: () => g.dx, y: () => g.dy, scale: () => g.s, ease: 'power2.inOut', duration: 0.6 }, 0.05)
        .to(main, { outlineOffset: 0, outlineColor: 'rgba(236,236,234,0)', duration: 0.3 }, 0.1)
        .to('.edition__over', { autoAlpha: 1, duration: 0.15 }, 0.62)
        .add(() => {}, 1);
      const overSplits = $$('.split-lines', $('.edition__over'));
      splitLineReveal(overSplits, { scroll: false, stagger: 0.1 });
      let shown = false;
      ScrollTrigger.create({
        trigger: '.edition__pin', start: 'top top', end: () => '+=' + innerHeight * 2.2,
        onUpdate: (self) => {
          const on = self.progress > 0.6;
          if (on === shown) return;
          shown = on;
          overSplits.forEach((x) => (on ? x._reveal.play() : x._reveal.reverse()));
        },
      });
    } else {
      $('.edition__over').style.opacity = 1;
    }

    // ---- Dark theme sections
    $$('[data-theme="dark"]').forEach((sec) => {
      ScrollTrigger.create({
        trigger: sec, start: 'top 55%', end: 'bottom 45%',
        onToggle: (self) => document.body.classList.toggle('is-dark', self.isActive),
      });
    });

    // ---- Parallax helpers
    $$('[data-speed]').forEach((el) => {
      gsap.to(el, { yPercent: () => +el.dataset.speed * 100, ease: 'none', scrollTrigger: { trigger: el, start: 'top bottom', end: 'bottom top', scrub: true } });
    });
    gsap.fromTo('.bar__bg', { yPercent: -8, scale: 1.1 }, { yPercent: 8, scale: 1, ease: 'none', scrollTrigger: { trigger: '.bar__hero', start: 'top bottom', end: 'bottom top', scrub: true } });

    // ---- Tour window expand
    if (!reduced) {
      const win = $('.tour__window'), timg = $('.tour__window img');
      // the frame opens from a smaller window while the picture, pushed in, pulls back; then it keeps drifting (parallax)
      gsap.fromTo(win, { clipPath: 'inset(16% 12% 16% 12%)' }, { clipPath: 'inset(0% 0% 0% 0%)', ease: 'power2.out',
        scrollTrigger: { trigger: win, start: 'top 92%', end: 'top 30%', scrub: true } });
      gsap.fromTo(timg, { scale: 1.45 }, { scale: 1.02, ease: 'power2.out',
        scrollTrigger: { trigger: win, start: 'top 92%', end: 'top 20%', scrub: true } });
      gsap.fromTo(timg, { yPercent: -7 }, { yPercent: 7, ease: 'none',
        scrollTrigger: { trigger: win, start: 'top bottom', end: 'bottom top', scrub: true } });
    }

    // ---- Footer letters
    gsap.from('.foot__word img', { clipPath: 'inset(0% 0% 100% 0%)', yPercent: 18, duration: 1.8, ease: 'expo.out', scrollTrigger: { trigger: '.foot__word', start: 'top 95%' } });

    // ---- Hall indicator
    const hallNum = $('.head__hall-num');
    const hallName = $('.head__hall-name');
    const setHall = (n, name) => {
      if (hallName.textContent === name) return;
      gsap.to([hallNum, hallName], {
        yPercent: -60, autoAlpha: 0, duration: 0.25, ease: 'power2.in', stagger: 0.03,
        onComplete: () => {
          hallNum.textContent = n; hallName.textContent = name;
          gsap.fromTo([hallNum, hallName], { yPercent: 60, autoAlpha: 0 }, { yPercent: 0, autoAlpha: 1, duration: 0.6, stagger: 0.04 });
        },
      });
    };
    $$('[data-hall]').forEach((sec) => {
      ScrollTrigger.create({
        trigger: sec, start: 'top 50%', end: 'bottom 50%',
        onToggle: (self) => self.isActive && setHall(sec.dataset.hall, sec.dataset.hallName),
      });
    });

    // ---- Storyline: click the chapter in the header to open the whole route and jump to any hall
    (() => {
      const trigger = $('.head__hall');
      const secs = $$('[data-hall]');
      if (!trigger || !secs.length) return;
      const panel = document.createElement('nav');
      panel.className = 'story'; panel.setAttribute('aria-label', 'Storyline'); panel.setAttribute('aria-hidden', 'true');
      panel.innerHTML = '<p class="story__k mono">The storyline</p><ol class="story__list">' + secs.map((s, i) =>
        `<li><button type="button" class="story__item" data-i="${i}"><span class="story__dot"></span><span class="story__n mono">${s.dataset.hall}</span><span class="story__t">${s.dataset.hallName}</span></button></li>`).join('') + '</ol>';
      document.body.appendChild(panel);
      const items = $$('.story__item', panel);
      let open = false;
      const activeIndex = () => {
        const mid = innerHeight * 0.5;
        let idx = 0;
        secs.forEach((s, i) => { const r = s.getBoundingClientRect(); if (r.top < mid && r.bottom > mid) idx = i; });
        return idx;
      };
      const set = (v) => {
        if (v === open) return;
        open = v;
        trigger.setAttribute('aria-expanded', String(v));
        panel.setAttribute('aria-hidden', String(!v));
        document.body.classList.toggle('story-open', v);
        if (v) {
          const a = activeIndex();
          items.forEach((b, i) => b.classList.toggle('is-current', i === a));
          panel.style.pointerEvents = 'auto';
          gsap.fromTo(panel, { autoAlpha: 0, y: -10 }, { autoAlpha: 1, y: 0, duration: 0.5, ease: 'expo.out', overwrite: true });
          gsap.fromTo(items, { autoAlpha: 0, x: -14 }, { autoAlpha: 1, x: 0, duration: 0.6, stagger: 0.035, ease: 'expo.out', delay: 0.05, overwrite: true });
        } else {
          panel.style.pointerEvents = 'none';
          gsap.to(panel, { autoAlpha: 0, y: -8, duration: 0.3, ease: 'power2.in', overwrite: true });
        }
      };
      trigger.addEventListener('click', (e) => { e.stopPropagation(); set(!open); });
      items.forEach((b) => b.addEventListener('click', () => {
        const s = secs[+b.dataset.i];
        set(false);
        const y = s.classList.contains('hero') ? 0 : s.matches('.foot') ? document.documentElement.scrollHeight : s.getBoundingClientRect().top + scrollY;
        if (lenis) lenis.scrollTo(y, { duration: 2, easing: (t) => 1 - Math.pow(1 - t, 4) }); else scrollTo({ top: y, behavior: 'smooth' });
      }));
      document.addEventListener('click', (e) => { if (open && !panel.contains(e.target)) set(false); });
      addEventListener('keydown', (e) => { if (e.key === 'Escape' && open) set(false); });
      gsap.set(panel, { autoAlpha: 0 });
    })();

    // ---- Lazy autoplay videos
    const io = new IntersectionObserver((entries) => {
      entries.forEach((e) => {
        const v = e.target;
        if (e.isIntersecting) { if (v.preload === 'none') v.preload = 'auto'; v.play().catch(() => {}); }
        else v.pause();
      });
    }, { rootMargin: '200px' });
    $$('video[data-autoplay]').forEach((v) => io.observe(v));
  }

  /* ---------------------------------------------------------
     Cocktails: accordion + floating image
  --------------------------------------------------------- */
  function buildCocktails() {
    const rows = $$('.crow');
    rows.forEach((row) => {
      const btn = $('.crow__btn', row);
      const panel = $('.crow__panel', row);
      btn.addEventListener('click', () => {
        const open = !row.classList.contains('is-open');
        rows.forEach((r) => {
          if (r !== row && r.classList.contains('is-open')) {
            r.classList.remove('is-open');
            $('.crow__btn', r).setAttribute('aria-expanded', 'false');
            gsap.to($('.crow__panel', r), { height: 0, duration: 0.9, ease: 'expo.inOut' });
          }
        });
        row.classList.toggle('is-open', open);
        btn.setAttribute('aria-expanded', String(open));
        gsap.to(panel, { height: open ? 'auto' : 0, duration: 1, ease: 'expo.inOut', onComplete: () => ScrollTrigger.refresh() });
        if (open) gsap.from($$('.crow__specs li, .crow__method, img', panel), { y: 30, autoAlpha: 0, stagger: 0.05, duration: 1, delay: 0.25 });
      });
    });

    if (!finePointer || reduced) return;
    const follow = $('.cfollow');
    const inner = $('.cfollow__inner');
    const imgs = {};
    rows.forEach((r) => {
      const im = new Image();
      im.src = r.dataset.img; im.alt = '';
      inner.appendChild(im);
      imgs[r.dataset.img] = im;
    });
    const p = { x: innerWidth / 2, y: innerHeight / 2, r: 0 };
    let visible = false;
    let lastT = performance.now();
    gsap.ticker.add(() => {
      const now = performance.now();
      const dt = Math.min(0.05, (now - lastT) / 1000);
      lastT = now;
      const k = 1 - Math.exp(-dt * 14);       // frame-rate independent easing: a short, soft lag behind the pointer
      const dx = mouse.x - p.x;
      p.x += dx * k;
      p.y += (mouse.y - p.y) * k;
      p.r += (gsap.utils.clamp(-10, 10, dx * 0.06) - p.r) * (1 - Math.exp(-dt * 8));
      // centred on the pointer (xPercent/yPercent = the image's own size, so it never drifts with the screen width)
      gsap.set(follow, { x: p.x, y: p.y, xPercent: -50, yPercent: -50, rotate: p.r });
    });
    let shown = null;
    const show = (src) => {
      if (shown !== src) {
        shown = src;
        Object.values(imgs).forEach((im) => gsap.to(im, { opacity: im === imgs[src] ? 1 : 0, scale: im === imgs[src] ? 1 : 1.15, duration: 0.6, ease: 'power3.out', overwrite: true }));
      }
      if (!visible) { visible = true; gsap.to(inner, { clipPath: 'inset(0% 0% 0% 0%)', duration: 0.8, ease: 'expo.out', overwrite: true }); }
    };
    const hide = () => {
      shown = null;
      if (!visible) return;
      visible = false;
      gsap.to(inner, { clipPath: 'inset(50% 50% 50% 50%)', duration: 0.6, ease: 'expo.out', overwrite: true });
    };
    // Whether the pointer is over a closed drink row is checked from the pointer's real position (on every move, scroll and
    // a short timer), not from enter/leave events: those are skipped when the page scrolls under a still pointer or the
    // pointer leaves the window, which left the drink stuck on screen.
    const probe = () => {
      const el = document.elementFromPoint(mouse.x, mouse.y);
      const b = el && el.closest ? el.closest('.crow__btn') : null;
      const r = b && b.closest('.crow');
      if (r && !r.classList.contains('is-open')) show(r.dataset.img); else hide();
    };
    addEventListener('pointermove', probe, { passive: true });
    addEventListener('scroll', probe, { passive: true });
    addEventListener('pointerdown', () => hide(), { passive: true });
    document.documentElement.addEventListener('pointerleave', hide);
    addEventListener('blur', hide);
    setInterval(probe, 250);
  }

  /* ---------------------------------------------------------
     Menu
  --------------------------------------------------------- */
  const menu = $('.menu');
  const menuBtn = $('.head__menu');
  const menuTl = gsap.timeline({ paused: true, defaults: { ease: 'expo.inOut' } })
    .set(menu, { visibility: 'visible' })
    .to('.menu__bg', { clipPath: 'inset(0% 0% 0% 0%)', duration: 1 })
    .from('.menu__list a', { yPercent: 110, stagger: 0.05, duration: 1.1, ease: 'expo.out' }, 0.45)
    .to('.menu__preview', { clipPath: 'inset(0% 0% 0% 0%)', duration: 1.1 }, 0.5)
    .from('.menu__foot', { autoAlpha: 0, y: 20, duration: 0.8, ease: 'expo.out' }, 0.8);
  function toggleMenu(force) {
    const open = typeof force === 'boolean' ? force : !document.body.classList.contains('menu-open');
    document.body.classList.toggle('menu-open', open);
    menuBtn.setAttribute('aria-expanded', String(open));
    menu.setAttribute('aria-hidden', String(!open));
    $('.head__menu-label').textContent = open ? 'Close' : 'Index';
    if (open) { menuTl.timeScale(1).play(); lenis?.stop(); }
    else { menuTl.timeScale(1.6).reverse(); lenis?.start(); }
  }
  menuBtn.addEventListener('click', () => toggleMenu());
  const prevImg = $('.menu__preview img');
  $$('.menu__list a').forEach((a) =>
    a.addEventListener('pointerenter', () => {
      if (prevImg.getAttribute('src') === a.dataset.img) return;
      gsap.to(prevImg, { autoAlpha: 0, scale: 1.08, duration: 0.25, onComplete: () => {
        prevImg.src = a.dataset.img;
        gsap.to(prevImg, { autoAlpha: 1, scale: 1, duration: 0.8, ease: 'expo.out' });
      } });
    })
  );

  /* ---------------------------------------------------------
     Product drawer
  --------------------------------------------------------- */
  const drawer = $('.drawer');
  const dPanel = $('.drawer__panel');
  let lastFocus = null;
  const drawerTl = gsap.timeline({ paused: true, defaults: { ease: 'expo.inOut' } })
    .set(drawer, { visibility: 'visible' })
    .to('.drawer__scrim', { opacity: 1, duration: 0.8 }, 0)
    .fromTo(dPanel, { xPercent: 100 }, { xPercent: 0, duration: 1.1 }, 0)
    .from('.drawer__img', { yPercent: 30, rotate: -8, autoAlpha: 0, duration: 1.4, ease: 'expo.out' }, 0.45)
    .from('.drawer__body > *', { y: 40, autoAlpha: 0, stagger: 0.05, duration: 1, ease: 'expo.out' }, 0.5);
  gsap.set(dPanel, { xPercent: 100 });

  function openProduct(id) {
    const p = products[id];
    if (!p) return;
    lastFocus = document.activeElement;
    $('.drawer__img').src = p.img;
    $('.drawer__img').alt = p.name;
    $('.drawer__cat').textContent = `${p.cat} — ${p.family}`;
    $('.drawer__title').textContent = p.name;
    $('.drawer__spec').innerHTML = `<dt>Strength</dt><dd>${p.abv}% vol.</dd><dt>Origin</dt><dd>Yerevan, Armenia</dd><dt>Formats</dt><dd>${p.sizes.map((s) => s[0]).join(' · ')}</dd>`;
    $('.drawer__text').textContent = p.text;
    const sizes = $('.drawer__sizes');
    sizes.innerHTML = p.sizes.map((s, i) => `<button class="size" role="radio" aria-checked="${i === 0}" data-i="${i}">${s[0]} <b>${fmt(s[1])}</b></button>`).join('');
    const cta = $('.drawer__cta');
    const setCta = (i) => {
      const s = p.sizes[i];
      cta.href = `mailto:${D.contact.email}?subject=${encodeURIComponent(`Reservation: ${p.name} ${s[0]}`)}&body=${encodeURIComponent(`Hello Istak,\n\nI would like to reserve ${p.name} (${s[0]}, ${fmt(s[1])}).\n\nName:\nPhone:\nDelivery address:\n`)}`;
    };
    setCta(0);
    $$('.size', sizes).forEach((b) => b.addEventListener('click', () => {
      $$('.size', sizes).forEach((x) => x.setAttribute('aria-checked', String(x === b)));
      setCta(+b.dataset.i);
    }));
    drawer.setAttribute('aria-hidden', 'false');
    lenis?.stop();
    drawerTl.timeScale(1).play(0);
    setTimeout(() => $('.drawer__close').focus({ preventScroll: true }), 400);
  }
  function closeProduct() {
    if (drawer.getAttribute('aria-hidden') === 'true') return;
    drawer.setAttribute('aria-hidden', 'true');
    drawerTl.timeScale(1.8).reverse();
    lenis?.start();
    lastFocus?.focus?.({ preventScroll: true });
  }
  document.addEventListener('click', (e) => {
    const o = e.target.closest('[data-open]');
    if (o) { e.preventDefault(); openProduct(o.dataset.open); }
    if (e.target.closest('[data-close]')) closeProduct();
  });
  document.addEventListener('keydown', (e) => {
    if (e.key === 'Escape') { closeProduct(); if (document.body.classList.contains('menu-open')) toggleMenu(false); }
    if ((e.key === 'Enter' || e.key === ' ') && e.target.matches('.work__niche')) { e.preventDefault(); openProduct(e.target.dataset.open); }
  });

  // before the loader finishes, the film already waits as a small window over black
  gsap.set('.hero__window', { clipPath: 'inset(40% 36% 40% 36%)' });
  gsap.set('.hero__pin', { backgroundColor: '#0a0a0a' });

  /* ---------------------------------------------------------
     Loader + age gate
  --------------------------------------------------------- */
  const loader = $('.loader');
  let verified = false;
  try { verified = sessionStorage.getItem('istak-age') === '1'; } catch (e) { /* storage unavailable */ }

  // wait only for fonts, and give the film at most a moment — it buffers while the visitor reads the gate
  const ready = Promise.race([
    Promise.all([
      document.fonts ? document.fonts.ready : Promise.resolve(),
      new Promise((res) => {
        if (heroVideo.readyState >= 3) return res();
        heroVideo.addEventListener('canplay', res, { once: true });
        heroVideo.addEventListener('error', res, { once: true });
      }),
    ]),
    new Promise((res) => setTimeout(res, 1500)),
  ]);

  // the logo, dim at first, is lit by a glint of light that sweeps across its letters
  const mark = $('.loader__mark');
  gsap.set(mark, { x: innerWidth / 2, y: innerHeight / 2, xPercent: -50, yPercent: -50 });
  const reveal = new Promise((res) => {
    if (reduced) { gsap.set($('img', mark), { opacity: 1 }); return res(); }
    gsap.timeline({ onComplete: () => setTimeout(res, 120) })
      .to($('img', mark), { opacity: 1, duration: 1.5, ease: 'power2.inOut' }, 0)
      .fromTo(mark, { '--sx': '170%' }, { '--sx': '-70%', duration: 1.5, ease: 'power2.inOut' }, 0);
  });
  // fly the logo into the navbar logo's exact place (the same size and position, so the handoff is invisible)
  const flyToNav = (dur) => {
    const t = $('.head__mark img').getBoundingClientRect();
    return gsap.to(mark, {
      x: t.left + t.width / 2, y: t.top + t.height / 2, scale: t.width / mark.offsetWidth,
      duration: dur, ease: 'expo.inOut',
    });
  };
  Promise.all([reveal, ready]).then(afterCount);

  function afterCount() {
    layoutHero();
    buildHero();
    buildScenes();
    buildCocktails();
    ScrollTrigger.refresh();
    if (verified) { flyToNav(0.95); return gsap.delayedCall(0.55, () => enter(true)); }
    flyToNav(1.05);
    gsap.timeline({ delay: 0.5 })
      .set('.loader__gate', { visibility: 'visible' })
      .from('.loader__gate > *', { y: 28, autoAlpha: 0, stagger: 0.07, duration: 0.9, ease: 'expo.out' });
  }

  $('[data-gate="yes"]').addEventListener('click', () => {
    try { sessionStorage.setItem('istak-age', '1'); } catch (e) { /* ignore */ }
    enter(false);
  });
  $('[data-gate="no"]').addEventListener('click', () => {
    const n = $('.loader__no');
    n.hidden = false;
    gsap.from(n, { y: 20, autoAlpha: 0, duration: 0.8 });
  });

  function enter(fast) {
    if (!heroVideo.dataset.skip) heroVideo.play().catch(() => {});
    window.__istakEntered = true;
    setTimeout(() => window.dispatchEvent(new Event('istak:enter')), fast ? 200 : 700);
    // layout reconstruction: the black lifts on a small window of film, the window opens to full-bleed,
    // and the interface builds itself around it. The corner logo sits exactly over the real navbar logo,
    // so as the black lifts the hand-off is invisible.
    const WIN = 'inset(40% 36% 40% 36%)';
    const tl = gsap.timeline({ defaults: { ease: 'expo.inOut' } });
    tl.to('.loader__inner', { autoAlpha: 0, duration: 0.35, ease: 'power2.in' })
      .to(loader, { autoAlpha: 0, duration: 0.7, ease: 'power2.inOut' }, '-=0.05')
      .fromTo('.hero__window', { clipPath: WIN }, { clipPath: 'inset(0% 0% 0% 0%)', duration: 1.7 }, '-=0.35')
      .fromTo(heroVideo, { scale: 1.4 }, { scale: 1.08, duration: 2.4, ease: 'power3.out' }, '<')
      .add(() => {
        loader.classList.add('is-done');
        loader.style.display = 'none';
        document.body.classList.remove('is-loading');
        lenis?.start();
        gsap.set('.hero__pin', { clearProps: 'backgroundColor' });
        // re-measure once the intro has settled, not mid-animation
        setTimeout(() => (window.requestIdleCallback || setTimeout)(() => ScrollTrigger.refresh()), 1800);
      }, '>-0.2')
      // the interface assembles: rules draw across, labels slide into their slots, controls arrive
      .from('.hero__rule', { scaleX: 0, duration: 1.5 }, '-=2.0')
      .from('.hero__top > span', { autoAlpha: 0, y: 14, duration: 1.0, stagger: 0.09, ease: 'expo.out' }, '<0.15')
      .from(['.head__hall', '.head__right'], { autoAlpha: 0, y: -12, duration: 1.0, stagger: 0.1, ease: 'expo.out' }, '<0.1')
      .from('.hero__kicker', { autoAlpha: 0, letterSpacing: '0.7em', duration: 1.7, ease: 'expo.out' }, '<0.2');
    const heroSplits = $$('.hero .split-lines');
    splitLineReveal(heroSplits, { scroll: false, stagger: 0.12 });
    heroSplits.forEach((s, i) => tl.add(() => s._reveal.play(), i ? '<0.22' : '<0.25'));
    tl.from('.hero__bottom', { autoAlpha: 0, y: 16, duration: 1.4, ease: 'expo.out' }, '<0.5');
  }

  /* ---------------------------------------------------------
     Resize
  --------------------------------------------------------- */
  let rw = innerWidth;
  let rt;
  window.addEventListener('resize', () => { clearTimeout(rt); rt = setTimeout(onResize, 200); });
  function onResize() {
    if (Math.abs(innerWidth - rw) < 2 && innerWidth < 820) return; // ignore mobile URL-bar resizes
    rw = innerWidth;
    layoutHero();
    ScrollTrigger.refresh();
  }
  window.addEventListener('load', () => ScrollTrigger.refresh());

  /* ---------------------------------------------------------
     Themed scrollbar: a hairline with a tick for every hall, a thumb that follows the scroll, drag + click to move
  --------------------------------------------------------- */
  (function scrollbar() {
    const bar = $('.sbar');
    const track = $('.sbar__track');
    if (!bar || !track) return;
    const thumb = $('.sbar__thumb'), fill = $('.sbar__fill'), num = $('.sbar__num');
    const halls = [['.hero', '0'], ['#manifesto', 'I'], ['#process', 'II'], ['#bottle', '—'], ['#collection', 'III'], ['#edition', 'IV'], ['#cocktails', 'V'], ['#bar', 'VI'], ['#tour', 'VII'], ['.foot', '—']]
      .map(([sel, label]) => ({ el: $(sel), label })).filter((h) => h.el);
    let ticks = [];
    const max = () => Math.max(1, document.documentElement.scrollHeight - innerHeight);
    const build = () => {
      ticks.forEach((t) => t.remove());
      ticks = halls.map((h) => {
        const p = Math.min(1, Math.max(0, (h.el.getBoundingClientRect().top + scrollY) / max()));
        const t = document.createElement('i');
        t.className = 'sbar__tick';
        t.style.top = (p * 100) + '%';
        t._p = p;
        track.appendChild(t);
        return t;
      });
    };
    build();
    ScrollTrigger.addEventListener('refresh', build);
    addEventListener('resize', build);

    let hideT;
    const update = () => {
      const p = Math.min(1, Math.max(0, scrollY / max()));
      thumb.style.top = (p * 100) + '%';
      fill.style.transform = `scaleY(${p})`;
      // the hall we are in: the last tick we have passed (with a little lead)
      let cur = 0;
      ticks.forEach((t, i) => { if (p + 0.004 >= t._p) cur = i; });
      ticks.forEach((t, i) => t.classList.toggle('is-on', i === cur));
      num.textContent = halls[cur] ? halls[cur].label : '';
    };
    const wake = () => { bar.classList.add('is-active'); clearTimeout(hideT); hideT = setTimeout(() => bar.classList.remove('is-active'), 1100); };
    addEventListener('scroll', () => { update(); wake(); }, { passive: true });
    gsap.ticker.add(update);

    // drag the thumb, or click anywhere on the track
    const go = (clientY) => {
      const r = track.getBoundingClientRect();
      const p = Math.min(1, Math.max(0, (clientY - r.top) / r.height));
      const y = p * max();
      if (lenis) lenis.scrollTo(y, { immediate: true }); else window.scrollTo(0, y);
      update(); wake();
    };
    let drag = false;
    track.addEventListener('pointerdown', (e) => { drag = true; track.setPointerCapture(e.pointerId); go(e.clientY); });
    track.addEventListener('pointermove', (e) => { if (drag) go(e.clientY); });
    const up = () => { drag = false; };
    track.addEventListener('pointerup', up);
    track.addEventListener('pointercancel', up);
    update();
  })();
})();
