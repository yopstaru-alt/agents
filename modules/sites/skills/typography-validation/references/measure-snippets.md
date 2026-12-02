# Сниппеты замеров

Все измерения — только скриптами (Playwright + Chrome / вкладка браузера),
не доверять числам от LLM. Примеры ниже исполняются в контексте страницы.

## 1. Мера строки (chars per line)

```js
// в контексте страницы
const about = document.querySelector('.course-about-text p');
const cs = getComputedStyle(about);
const c = document.createElement('canvas').getContext('2d');
c.font = cs.font;
const w = about.getBoundingClientRect().width;
const avg = c.measureText(about.textContent).width / about.textContent.length;
const perLine = Math.round(w / avg); // норма 60–75 для сплошного текста
```

## 2. Контраст всех текстовых пар

```js
const hex = (c) => {
  const m = c.match(/rgba?\(([\d.]+),\s*([\d.]+),\s*([\d.]+)(?:,\s*([\d.]+))?\)/);
  return m && { r: +m[1], g: +m[2], b: +m[3], a: m[4] === undefined ? 1 : +m[4] };
};
const lum = ({ r, g, b }) => {
  const f = (v) => { v /= 255; return v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4); };
  return 0.2126 * f(r) + 0.7152 * f(g) + 0.0722 * f(b);
};
const ratio = (a, b) => { const l1 = lum(a), l2 = lum(b); return (Math.max(l1, l2) + 0.05) / (Math.min(l1, l2) + 0.05); };
const bgOf = (el) => {
  let n = el;
  while (n && n !== document.documentElement) {
    const c = hex(getComputedStyle(n).backgroundColor);
    if (c && c.a > 0.9) return c;
    n = n.parentElement;
  }
  return { r: 255, g: 255, b: 255, a: 1 };
};
// собрать элементы с собственным текстом, для каждого:
// size = parseFloat(getComputedStyle(el).fontSize);
// bold = parseInt(getComputedStyle(el).fontWeight, 10) >= 700;
// large = size >= 24 || (size >= 18.66 && bold);
// порог: ratio(fg, bg) < (large ? 3 : 4.5) → нарушение
```

## 3. axe-core через Playwright

```js
const axeSource = fs.readFileSync(require.resolve('axe-core/axe.min.js'), 'utf8');
await page.addScriptTag({ content: axeSource });
const r = await page.evaluate(async () => {
  const res = await axe.run(document, { runOnly: ['wcag2aa'] });
  return res.violations.map(v => ({ id: v.id, nodes: v.nodes.length, targets: v.nodes.slice(0,5).map(n => n.target.join(' ')) }));
});
```

## 4. Фокус клавиатуры

```js
// вызвать фокус программно и проверить видимость
for (const el of document.querySelectorAll('.module-work, .nav-links a, .btn')) {
  el.focus();
  const cs = getComputedStyle(el);
  // если el.matches(':focus-visible') === true, а outlineStyle === 'none' → фокус невидим
}
```

## 5. Hover-состояния

```js
const mod = page.locator('.module-work').first();
await mod.scrollIntoViewIfNeeded();
await mod.hover();
await page.waitForTimeout(350);
// проверить: visibility/opacity элемента-тултипа, его boundingRect
// (не должен перекрывать соседний смысловой блок; курсор не 'help')
```

## 6. Тап-таргеты

```js
[...document.querySelectorAll('a,button,input,label')]
  .filter(el => { const r = el.getBoundingClientRect(); return r.width && r.height; })
  .map(el => ({ tag: el.tagName, w: Math.round(el.getBoundingClientRect().width), h: Math.round(el.getBoundingClientRect().height) }))
  .filter(t => t.w < 44 || t.h < 44); // идеал ≥44, минимум ≥24
```

## 7. Скриншоты Playwright (полная страница + ширины)

```js
const ctx = await browser.newContext({ viewport: { width: 1440, height: 900 } });
const page = await ctx.newPage();
await page.goto(url, { waitUntil: 'networkidle' });
await page.evaluate(async () => { // прогнать скролл для lazy-изображений
  await new Promise((res) => {
    let y = 0;
    const step = () => { y += 600; window.scrollTo(0, y);
      if (y < document.body.scrollHeight) setTimeout(step, 20); else { window.scrollTo(0, 0); setTimeout(res, 200); } };
    step();
  });
});
await page.screenshot({ path: out, fullPage: true });
```

Снимать минимум: 1440 (fullPage + секции + hover), 390 (fullPage), при необходимости 768/1024.
