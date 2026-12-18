const { test, expect } = require("@playwright/test")

test("country search, keyboard, paste, and submit", async ({ page }) => {
  await page.setViewportSize({ width: 1280, height: 900 })
  await page.goto("http://127.0.0.1:3000/demo/forms/phone_input", { waitUntil: "networkidle" })

  const trigger = page.locator("#studio-phone_country_trigger")
  const country = page.locator("#studio-phone_country")
  const number = page.locator("#studio-phone")

  await expect(trigger).toContainText("US +1")
  await expect(country).toHaveValue("US")

  await trigger.click()
  const search = page.locator("#studio-phone_country_search")
  await search.fill("Australia")
  await expect(page.getByRole("option", { name: "Australia" })).toBeVisible()
  await expect(page.getByRole("option", { name: "Bahamas" })).toHaveCount(0)

  await search.fill("gb")
  await expect(page.getByRole("option", { name: "United Kingdom" })).toBeVisible()

  await search.fill("+64")
  await expect(page.getByRole("option", { name: "New Zealand" })).toBeVisible()

  await search.press("Escape")
  await expect(search).toBeHidden()
  await expect(trigger).toBeFocused()

  await trigger.press("ArrowDown")
  const keyboardSearch = page.locator("#studio-phone_country_search")
  await keyboardSearch.press("ArrowDown")
  await keyboardSearch.press("Enter")
  await expect(country).toHaveValue("GB")
  await expect(trigger).toContainText("GB +44")

  await number.focus()
  await number.fill("+61 412 345 678")
  await expect(number).toHaveValue("412 345 678")
  await expect(country).toHaveValue("AU")
  await expect(trigger).toContainText("AU +61")

  await page.getByRole("button", { name: "Save number" }).click()
  await expect(page.locator("#phone-submission")).toContainText("AU 412 345 678")
})
