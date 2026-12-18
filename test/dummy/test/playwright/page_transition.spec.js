const { test, expect } = require('@playwright/test')

const ARTIFACTS = '/opt/cursor/artifacts'

test.use({
  viewport: { width: 1440, height: 900 },
  deviceScaleFactor: 2
})

function demo(shell, query = '') {
  const extra = query ? `&${query}` : ''
  return `http://127.0.0.1:3000/demo/page_transition?shell=${shell}${extra}`
}

async function assertBarStaysClickable(page) {
  const link = page.locator('#library-link')
  await expect(link).toBeVisible()
  await expect(link).toHaveCSS('visibility', 'visible')
  const hit = await link.evaluate((element) => {
    const box = element.getBoundingClientRect()
    const target = document.elementFromPoint(box.x + box.width / 2, box.y + box.height / 2)
    return element.contains(target)
  })
  expect(hit).toBe(true)
}

test('page layout clears the column and keeps the bar', async ({ page }) => {
  await page.goto(demo('page'), { waitUntil: 'networkidle' })
  await expect(page.locator('#story')).toHaveText('Harbour')
  await page.screenshot({ path: `${ARTIFACTS}/page-layout-before.png` })

  await page.locator('#slow-link').click()
  await expect(page.locator('html')).toHaveAttribute('data-fp-page-transition', 'clearing')
  await expect(page.locator('main.fp-page-layout-main')).toHaveCSS('visibility', 'hidden')
  await expect(page.locator('footer.fp-page-layout-footer')).toHaveCSS('visibility', 'hidden')
  await expect(page.locator('.fp-layout-top-nav')).toHaveCSS('visibility', 'visible')
  await assertBarStaysClickable(page)
  await page.screenshot({ path: `${ARTIFACTS}/page-layout-clearing.png` })

  await expect(page.locator('#story')).toHaveText('Dock')
  await expect(page.locator('html')).not.toHaveAttribute('data-fp-page-transition', 'clearing')
  await expect(page.locator('main.fp-page-layout-main')).toHaveCSS('visibility', 'visible')
  await expect(page.locator('footer.fp-page-layout-footer')).toHaveCSS('visibility', 'visible')
})

test('sidebar layout clears the pane and keeps the rail and the bar', async ({ page }) => {
  await page.goto(demo('sidebar'), { waitUntil: 'networkidle' })
  await page.locator('#slow-link').click()
  await expect(page.locator('html')).toHaveAttribute('data-fp-page-transition', 'clearing')
  await expect(page.locator('#story-card')).toHaveCSS('visibility', 'hidden')
  await expect(page.locator('.fp-layout-top-nav')).toHaveCSS('visibility', 'visible')
  await expect(page.locator('#rail-label')).toBeVisible()
  await expect(page.locator('#rail-label')).toHaveCSS('visibility', 'visible')
  await assertBarStaysClickable(page)
  const railHit = await page.locator('#rail-dock').evaluate((element) => {
    const box = element.getBoundingClientRect()
    const target = document.elementFromPoint(box.x + box.width / 2, box.y + box.height / 2)
    return element.contains(target)
  })
  expect(railHit).toBe(true)
  await page.screenshot({ path: `${ARTIFACTS}/sidebar-layout-clearing.png` })

  await expect(page.locator('#story')).toHaveText('Dock')
  await expect(page.locator('#story-card')).toHaveCSS('visibility', 'visible')
})

test('back shows the cached page without clearing', async ({ page }) => {
  await page.goto(demo('page'), { waitUntil: 'networkidle' })
  await page.evaluate(() => {
    window.__pageTransitionCleared = false
    document.addEventListener('turbo:visit', (event) => {
      if (event.detail?.action !== 'restore' && document.documentElement.getAttribute('data-fp-page-transition') === 'clearing') {
        window.__pageTransitionCleared = true
      }
    })
    new MutationObserver(() => {
      if (document.documentElement.getAttribute('data-fp-page-transition') === 'clearing') {
        window.__pageTransitionCleared = true
      }
    }).observe(document.documentElement, { attributes: true, attributeFilter: ['data-fp-page-transition'] })
  })

  await page.locator('#dock-link').click()
  await expect(page.locator('#story')).toHaveText('Dock')
  await page.evaluate(() => { window.__pageTransitionCleared = false })
  await page.goBack()
  await expect(page.locator('#story')).toHaveText('Harbour')
  await expect(page.locator('html')).not.toHaveAttribute('data-fp-page-transition', 'clearing')
  expect(await page.evaluate(() => window.__pageTransitionCleared)).toBe(false)
})

test('back during a slow visit shows the cached page at once', async ({ page }) => {
  await page.goto(demo('page'), { waitUntil: 'networkidle' })
  await page.locator('#dock-link').click()
  await expect(page.locator('#story')).toHaveText('Dock')

  await page.locator('#slow-link').click()
  await expect(page.locator('html')).toHaveAttribute('data-fp-page-transition', 'clearing')
  await expect(page.locator('main.fp-page-layout-main')).toHaveCSS('visibility', 'hidden')

  await page.goBack()
  await expect(page.locator('html')).not.toHaveAttribute('data-fp-page-transition', 'clearing', { timeout: 800 })
  await expect(page.locator('#story')).toHaveText('Harbour', { timeout: 800 })
  await expect(page.locator('main.fp-page-layout-main')).toHaveCSS('visibility', 'visible')
})

test('a turbo frame does not clear the page', async ({ page }) => {
  await page.goto(demo('page'), { waitUntil: 'networkidle' })
  await page.evaluate(() => {
    window.__pageTransitionVisit = false
    document.addEventListener('turbo:visit', () => {
      window.__pageTransitionVisit = true
    })
  })

  await page.locator('#frame-link').click()
  await expect(page.locator('#note-copy')).toHaveText('A note in the margin.')
  await expect(page.locator('#story')).toHaveText('Harbour')
  await expect(page.locator('html')).not.toHaveAttribute('data-fp-page-transition', 'clearing')
  expect(await page.evaluate(() => window.__pageTransitionVisit)).toBe(false)
})

test('a failed visit brings the column back', async ({ page }) => {
  await page.goto(demo('page'), { waitUntil: 'networkidle' })
  await page.route('**/demo/page_transition?*story=Missing*', (route) => route.abort('failed'))

  await page.locator('#offline-link').click()
  await expect(page.locator('#story')).toHaveText('Harbour')
  await expect(page.locator('html')).not.toHaveAttribute('data-fp-page-transition', 'clearing')
  await expect(page.locator('main.fp-page-layout-main')).toHaveCSS('visibility', 'visible')
})

test('a same-page hash link does not clear the page', async ({ page }) => {
  await page.goto(demo('page'), { waitUntil: 'networkidle' })
  await page.evaluate(() => {
    window.__pageTransitionCleared = false
    new MutationObserver(() => {
      if (document.documentElement.getAttribute('data-fp-page-transition') === 'clearing') {
        window.__pageTransitionCleared = true
      }
    }).observe(document.documentElement, { attributes: true, attributeFilter: ['data-fp-page-transition'] })
  })

  await page.locator('#hash-link').click()
  await expect(page).toHaveURL(/#story$/)
  await expect(page.locator('#story')).toHaveText('Harbour')
  await expect(page.locator('html')).not.toHaveAttribute('data-fp-page-transition', 'clearing')
  expect(await page.evaluate(() => window.__pageTransitionCleared)).toBe(false)
})
