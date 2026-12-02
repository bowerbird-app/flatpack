# frozen_string_literal: true

require "test_helper"

class InlineEditPlaceholderCaretTest < ActionDispatch::SystemTestCase
  parallelize(workers: 1)
  Capybara.default_max_wait_time = 5

  driven_by :selenium, using: :headless_chrome, screen_size: [1440, 1200] do |options|
    options.add_argument("--no-sandbox")
    options.add_argument("--disable-dev-shm-usage")
    options.add_argument("--disable-gpu")
  end

  EMPTY = "#placeholder [role='textbox']"
  PLAIN = "#plain [role='textbox']"
  RICH = "#rich [role='textbox']"
  SHORT = "#short-error [role='textbox']"

  test "empty text field keeps the caret at the left edge" do
    visit "/demo/inline_edit"
    freeze_motion

    activate_with_enter
    assert_editing_caret_at_start

    blur_empty_field
    assert_placeholder_visible

    rest = surface_box(EMPTY)
    click_surface_ratio(EMPTY, 0.5)
    editing = surface_box(EMPTY)
    assert_operator((rest["width"] - editing["width"]).abs, :<=, 1)
    assert_operator((rest["height"] - editing["height"]).abs, :<=, 1)
    assert_operator((rest["x"] - editing["x"]).abs, :<=, 1)
    assert_editing_caret_at_start

    [0.05, 0.5, 0.95].each do |ratio|
      blur_empty_field
      assert_operator surface_box(EMPTY)["width"], :>, 80
      click_surface_ratio(EMPTY, ratio)
      assert_editing_caret_at_start
    end

    blur_empty_field
    click_surface_ratio(EMPTY, 0.5)
    find(EMPTY).send_keys("a")
    assert_equal "a", field_text(EMPTY)
    watch_mutations(EMPTY)
    find(EMPTY).send_keys("b")
    assert_equal ["characterData"], mutations
    assert_equal "ab", field_text(EMPTY)
    typed = caret_metrics(EMPTY)
    assert typed["collapsed"], typed.inspect
    assert_equal 2, typed["offset"]

    find(EMPTY).send_keys(:backspace, :backspace)
    cleared = caret_metrics(EMPTY)
    assert_equal "", cleared["text"], cleared.inspect
    refute_equal " ", cleared["text"]
    assert_equal "none", cleared["before"]
    assert cleared["collapsed"], cleared.inspect
    assert_equal 0, cleared["offset"]
    assert_operator cleared["leftDelta"].abs, :<=, 1
    assert_includes find("#placeholder .fp-inline-edit")[:class], "is-editing"
  end

  test "plain mode types the next character without a leading space" do
    visit "/demo/inline_edit"
    freeze_motion

    find(PLAIN).click
    find(PLAIN).send_keys([:control, "a"], :backspace, "Q")

    typed = page.evaluate_script(<<~JS, PLAIN)
      (() => {
        const surface = document.querySelector(arguments[0])
        return {text: surface.textContent, inner: surface.innerText}
      })()
    JS
    assert_equal "Q", typed["text"].delete("\u00a0")
    refute_match(/\A[ \u00a0]/, typed["text"])
    assert_equal "Q", typed["inner"].delete("\u00a0").sub(/\n+\z/, "")
  end

  test "rich mode keeps a cleared caret on the first line" do
    visit "/demo/inline_edit"
    freeze_motion

    find(RICH).click
    find(RICH).send_keys([:control, "a"], :backspace)

    metrics = caret_metrics(RICH)
    assert metrics["collapsed"], metrics.inspect
    assert_operator metrics["topDelta"], :>=, -1
    assert_operator metrics["topDelta"], :<, metrics["lineHeight"] * 0.5
    assert_equal "none", metrics["before"]
  end

  test "empty field keeps its width and the pencil, and content still grows" do
    visit "/demo/inline_edit"
    freeze_motion

    scroll_into_view(EMPTY)
    rest = surface_box(EMPTY)
    pencil = status_box("#placeholder")
    floor = token_floor(EMPTY)
    assert_operator rest["width"], :>=, floor - 1, rest.inspect

    click_surface_ratio(EMPTY, 0.5)
    editing = surface_box(EMPTY)
    moved = status_box("#placeholder")
    assert_operator((rest["width"] - editing["width"]).abs, :<=, 1, {rest: rest, editing: editing}.inspect)
    assert_operator((pencil["x"] - rest["x"] - (moved["x"] - editing["x"])).abs, :<=, 1, {pencil: pencil, moved: moved}.inspect)
    assert_operator((pencil["y"] - rest["y"] - (moved["y"] - editing["y"])).abs, :<=, 1, {pencil: pencil, moved: moved}.inspect)
    assert_operator editing["width"], :>=, floor - 1
    assert_match(/\dpx\z/, inline_min_width(EMPTY))

    blur_empty_field
    assert_equal "", inline_min_width(EMPTY)

    click_surface_ratio(EMPTY, 0.5)
    held = surface_box(EMPTY)
    find(EMPTY).send_keys(" and a longer title that must grow the field")
    grown = surface_box(EMPTY)
    assert_operator grown["width"], :>, held["width"] + 8

    short = surface_box(SHORT)
    click_surface_ratio(SHORT, 0.5)
    find(SHORT).send_keys(" plus more words")
    assert_operator surface_box(SHORT)["width"], :>, short["width"] + 8

    click_surface_ratio(RICH, 0.2)
    find(RICH).send_keys([:control, "a"], :backspace)
    assert_operator surface_box(RICH)["width"], :>=, token_floor(RICH) - 1
  end

  test "a wrapped heading has aria-placeholder" do
    visit "/demo/inline_edit"

    assert_selector "#page-title [role='textbox'][aria-placeholder='Untitled']"
  end

  private

  def scroll_into_view(selector)
    page.execute_script(<<~JS, selector)
      document.querySelector(arguments[0]).scrollIntoView({block: "center", inline: "nearest"})
    JS
  end

  def click_surface_ratio(selector, ratio)
    page.execute_script(<<~JS, selector)
      document.querySelector(arguments[0]).scrollIntoView({block: "center", inline: "nearest"})
    JS
    rect = page.evaluate_script(<<~JS, selector)
      (() => {
        const box = document.querySelector(arguments[0]).getBoundingClientRect()
        return {left: box.left, top: box.top, width: box.width, height: box.height}
      })()
    JS
    x = rect["left"] + (rect["width"] * ratio)
    y = rect["top"] + (rect["height"] / 2.0)
    page.driver.browser.action.move_to_location(x, y).click.perform
  end

  def activate_with_enter
    page.execute_script(<<~JS, EMPTY)
      (() => {
        const surface = document.querySelector(arguments[0])
        surface.focus()
        surface.dispatchEvent(new KeyboardEvent("keydown", {key: "Enter", bubbles: true, cancelable: true}))
      })()
    JS
  end

  def blur_empty_field
    find("#inline-edit-server-note").click
    assert_no_selector "#placeholder .fp-inline-edit.is-editing"
  end

  def assert_editing_caret_at_start
    metrics = caret_metrics(EMPTY)
    assert_includes find("#placeholder .fp-inline-edit")[:class], "is-editing"
    assert metrics["collapsed"], metrics.inspect
    assert_equal 0, metrics["offset"], metrics.inspect
    assert metrics["atZero"], metrics.inspect
    assert_operator metrics["leftDelta"].abs, :<=, 1
    assert_equal "none", metrics["before"]
  end

  def assert_placeholder_visible
    metrics = caret_metrics(EMPTY)
    assert_includes metrics["before"], "Untitled kit"
    refute_equal "none", metrics["before"]
  end

  def field_text(selector)
    page.evaluate_script(<<~JS, selector)
      document.querySelector(arguments[0]).textContent
    JS
  end

  def inline_min_width(selector)
    page.evaluate_script(<<~JS, selector)
      document.querySelector(arguments[0]).style.minWidth
    JS
  end

  def status_box(section)
    page.evaluate_script(<<~JS, section)
      (() => {
        const box = document.querySelector(arguments[0] + " .fp-inline-edit__status").getBoundingClientRect()
        return {x: box.x, y: box.y}
      })()
    JS
  end

  def token_floor(selector)
    page.evaluate_script(<<~JS, selector)
      (() => {
        const surface = document.querySelector(arguments[0])
        const style = getComputedStyle(surface)
        const declared = style.getPropertyValue("--inline-edit-min-width").trim()
        const count = parseFloat(declared) || 8
        const probe = document.createElement("span")
        probe.textContent = "0"
        probe.style.position = "absolute"
        probe.style.visibility = "hidden"
        probe.style.fontFamily = style.fontFamily
        probe.style.fontSize = style.fontSize
        probe.style.fontWeight = style.fontWeight
        probe.style.fontStyle = style.fontStyle
        probe.style.letterSpacing = style.letterSpacing
        document.body.appendChild(probe)
        const width = probe.getBoundingClientRect().width * count
        probe.remove()
        return width
      })()
    JS
  end

  def surface_box(selector)
    page.evaluate_script(<<~JS, selector)
      (() => {
        const rect = document.querySelector(arguments[0]).getBoundingClientRect()
        return {width: rect.width, height: rect.height, x: rect.x, y: rect.y}
      })()
    JS
  end

  def watch_mutations(selector)
    page.execute_script(<<~JS, selector)
      (() => {
        window.__mutations = []
        const surface = document.querySelector(arguments[0])
        const observer = new MutationObserver((records) => {
          records.forEach((record) => window.__mutations.push(record.type))
        })
        observer.observe(surface, {subtree: true, characterData: true, childList: true, attributes: true})
      })()
    JS
  end

  def mutations
    page.evaluate_script("window.__mutations")
  end

  def caret_metrics(selector)
    page.evaluate_script(<<~JS, selector)
      (() => {
        const surface = document.querySelector(arguments[0])
        const selection = document.getSelection()
        const box = surface.getBoundingClientRect()
        const style = getComputedStyle(surface)
        const padLeft = parseFloat(style.paddingLeft) || 0
        const padTop = parseFloat(style.paddingTop) || 0
        const lineHeight = parseFloat(style.lineHeight) || (parseFloat(style.fontSize) * 1.2)
        const before = getComputedStyle(surface, "::before").content
        const base = {
          collapsed: false,
          offset: null,
          atZero: false,
          leftDelta: null,
          topDelta: null,
          before,
          text: surface.textContent,
          lineHeight,
          width: box.width,
          height: box.height
        }
        if (!selection || selection.rangeCount === 0) return base

        const range = selection.getRangeAt(0)
        const probe = range.cloneRange()
        probe.selectNodeContents(surface)
        probe.setEnd(range.startContainer, range.startOffset)
        const rects = range.getClientRects()
        let rect = rects.length ? rects[0] : range.getBoundingClientRect()
        if (!rect || rect.height === 0) {
          const marker = document.createElement("span")
          marker.setAttribute("data-caret-probe", "true")
          marker.textContent = "\\u200b"
          range.insertNode(marker)
          rect = marker.getBoundingClientRect()
          marker.remove()
        }

        return {
          collapsed: selection.isCollapsed,
          offset: range.startOffset,
          atZero: range.collapsed && probe.toString() === "",
          leftDelta: rect.left - (box.left + padLeft),
          topDelta: rect.top - (box.top + padTop),
          before,
          text: surface.textContent,
          lineHeight,
          width: box.width,
          height: box.height
        }
      })()
    JS
  end

  def freeze_motion
    page.execute_script(<<~JS)
      const sheet = document.createElement("style")
      sheet.textContent = "*, *::before, *::after { transition: none !important; animation: none !important; }"
      document.head.appendChild(sheet)
    JS
  end
end
