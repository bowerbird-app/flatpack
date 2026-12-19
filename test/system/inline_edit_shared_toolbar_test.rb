# frozen_string_literal: true

require "test_helper"

class InlineEditSharedToolbarTest < ActionDispatch::SystemTestCase
  parallelize(workers: 1)
  Capybara.default_max_wait_time = 8

  driven_by :selenium, using: :headless_chrome, screen_size: [1440, 1400] do |options|
    options.add_argument("--no-sandbox")
    options.add_argument("--disable-dev-shm-usage")
    options.add_argument("--disable-gpu")
  end

  test "rich fields share one toolbar and formatting follows the active field" do
    visit "/demo/inline_edit/bench"
    wait_for_controller("#rich-bench [data-flat-pack--inline-edit-name-value='bench[rich_0]']")

    assert_equal 1, page.evaluate_script("[...document.querySelectorAll('template[data-flat-pack-inline-edit-toolbar]')].filter((node) => !node.closest('turbo-frame')).length")
    assert_equal 1, page.evaluate_script("document.querySelectorAll('turbo-frame#inline-edit-bench template[data-flat-pack-inline-edit-toolbar]').length")
    assert_equal 0, page.evaluate_script("document.querySelectorAll('#plain-bench .flat-pack-richtext-bubble-menu').length")

    select_rich("#rich-bench [data-flat-pack--inline-edit-name-value='bench[rich_0]']")
    assert_toolbar_on("#rich-bench [data-flat-pack--inline-edit-name-value='bench[rich_0]']")

    find("[data-flat-pack-inline-edit-toolbar-live] button[data-command='italic']").click
    italic = page.evaluate_script("document.querySelector(\"#rich-bench [data-flat-pack--inline-edit-name-value='bench[rich_0]'] [role=textbox]\").innerHTML")
    assert_match(/<(em|i)\b/i, italic)

    select_rich("#rich-bench [data-flat-pack--inline-edit-name-value='bench[rich_1]']")
    assert_toolbar_on("#rich-bench [data-flat-pack--inline-edit-name-value='bench[rich_1]']")
    assert_equal 1, page.evaluate_script("document.querySelectorAll('[data-flat-pack-inline-edit-toolbar-live]').length")
    first_html = page.evaluate_script("document.querySelector(\"#rich-bench [data-flat-pack--inline-edit-name-value='bench[rich_0]'] [role=textbox]\").innerHTML")
    refute_match(/<(em|i)\b/i, page.evaluate_script("document.querySelector(\"#rich-bench [data-flat-pack--inline-edit-name-value='bench[rich_1]'] [role=textbox]\").innerHTML"))
    assert_match(/<(em|i)\b/i, first_html)
  end

  test "a turbo frame, a dialog, and a transformed ancestor keep the toolbar usable" do
    visit "/demo/inline_edit/bench"
    wait_for_controller("#frame-bench [data-flat-pack--inline-edit-name-value='bench[frame_0]']")

    select_rich("#frame-bench [data-flat-pack--inline-edit-name-value='bench[frame_0]']")
    assert_toolbar_on("#frame-bench [data-flat-pack--inline-edit-name-value='bench[frame_0]']")

    page.execute_script("document.querySelector('#inline-edit-dialog').showModal()")
    select_rich("#dialog-rich")
    assert_toolbar_on("#dialog-rich")
    gap = page.evaluate_script(<<~JS)
      (() => {
        const selection = window.getSelection().getRangeAt(0).getBoundingClientRect()
        const toolbar = document.querySelector("[data-flat-pack-inline-edit-toolbar-live]").getBoundingClientRect()
        return selection.top - toolbar.bottom
      })()
    JS
    assert_operator gap, :>=, 0

    page.execute_script("document.querySelector('#inline-edit-dialog').close()")
    select_rich("#transformed-rich")
    assert_toolbar_on("#transformed-rich")
    moved_gap = page.evaluate_script(<<~JS)
      (() => {
        const selection = window.getSelection().getRangeAt(0).getBoundingClientRect()
        const toolbar = document.querySelector("[data-flat-pack-inline-edit-toolbar-live]").getBoundingClientRect()
        return selection.top - toolbar.bottom
      })()
    JS
    assert_in_delta 8, moved_gap, 2
  end

  test "turbo cache cleanup drops the live toolbar" do
    visit "/demo/inline_edit"
    wait_for_controller("#rich [data-controller~='flat-pack--inline-edit']")
    select_rich("#rich [data-controller~='flat-pack--inline-edit']")
    assert_toolbar_on("#rich [data-controller~='flat-pack--inline-edit']")

    page.execute_script("document.dispatchEvent(new Event('turbo:before-cache'))")
    assert_equal 0, page.evaluate_script("document.querySelectorAll('[data-flat-pack-inline-edit-toolbar-live]').length")
  end

  test "keyboard editing still saves a plain title" do
    visit "/demo/inline_edit"
    surface = find("#title [role='textbox']")
    surface.send_keys(:enter)
    assert_selector "#title .fp-inline-edit.is-editing"
    surface.send_keys([:control, "a"], "Keyboard title", :enter)
    assert_no_selector "#title .fp-inline-edit.is-editing"
    assert_text "Keyboard title"
  end

  test "status marks cover hover, saving, saved, and error" do
    visit "/demo/inline_edit"
    wait_for_controller("#title [data-controller~='flat-pack--inline-edit']")

    find("#title .fp-inline-edit").hover
    hover_opacity = page.evaluate_script(<<~JS)
      (() => {
        const badge = document.querySelector("#title .fp-inline-edit__status-badge")
        return Number.parseFloat(window.getComputedStyle(badge).opacity)
      })()
    JS
    assert_operator hover_opacity, :>, 0.5

    page.execute_script(<<~JS)
      const original = window.fetch.bind(window)
      window.fetch = (...args) => new Promise((resolve, reject) => {
        window.__releaseInlineEditSave = () => original(...args).then(resolve, reject)
      })
    JS
    surface = find("#title [role='textbox']")
    surface.send_keys(:enter)
    surface.send_keys([:control, "a"], "Saving title", :enter)
    assert_selector "#title .fp-inline-edit.is-state-saving"
    page.execute_script("window.__releaseInlineEditSave()")
    assert_selector "#title .fp-inline-edit.is-state-saved"
    assert_no_selector "#title .fp-inline-edit.is-editing"
    page.execute_script("delete window.__releaseInlineEditSave")
    visit "/demo/inline_edit"
    wait_for_controller("#error-field")

    fail_surface = find("#error-field [role='textbox']")
    fail_surface.send_keys(:enter)
    fail_surface.send_keys([:control, "a"], "Broken title", :enter)
    assert_selector "#error-field.is-error"
    assert_selector "#error-field.is-state-error"
  end

  test "leaving edit removes the live toolbar" do
    visit "/demo/inline_edit"
    wait_for_controller("#rich [data-controller~='flat-pack--inline-edit']")
    select_rich("#rich [data-controller~='flat-pack--inline-edit']")
    assert_toolbar_on("#rich [data-controller~='flat-pack--inline-edit']")

    find("#rich [role='textbox']").send_keys(:escape)
    assert_equal 0, page.evaluate_script("document.querySelectorAll('[data-flat-pack-inline-edit-toolbar-live]').length")
  end

  private

  def wait_for_controller(selector)
    Timeout.timeout(Capybara.default_max_wait_time) do
      loop do
        ready = page.evaluate_script(<<~JS)
          (() => {
            const element = document.querySelector(#{selector.to_json})
            return Boolean(window.Stimulus && element && window.Stimulus.getControllerForElementAndIdentifier(element, "flat-pack--inline-edit"))
          })()
        JS
        break if ready
        sleep 0.05
      end
    end
  end

  def select_rich(selector)
    page.execute_script(<<~JS)
      const field = document.querySelector(#{selector.to_json})
      const surface = field.querySelector("[role=textbox]")
      surface.scrollIntoView({block: "center"})
      surface.click()
      const range = document.createRange()
      range.selectNodeContents(surface)
      const selection = window.getSelection()
      selection.removeAllRanges()
      selection.addRange(range)
      document.dispatchEvent(new Event("selectionchange"))
    JS
  end

  def assert_toolbar_on(selector)
    state = page.evaluate_script(<<~JS)
      (() => {
        const field = document.querySelector(#{selector.to_json})
        const toolbar = document.querySelector("[data-flat-pack-inline-edit-toolbar-live]")
        const rect = toolbar && toolbar.getBoundingClientRect()
        return {
          parent: Boolean(toolbar && toolbar.parentElement === field),
          visible: Boolean(rect && rect.width > 0 && rect.height > 0 && !toolbar.hidden),
          count: document.querySelectorAll("[data-flat-pack-inline-edit-toolbar-live]").length
        }
      })()
    JS
    assert state["parent"], "toolbar should mount on #{selector}"
    assert state["visible"], "toolbar should be visible for #{selector}"
    assert_equal 1, state["count"]
  end
end
