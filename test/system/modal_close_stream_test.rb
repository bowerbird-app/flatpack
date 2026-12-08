# frozen_string_literal: true

require "test_helper"

class ModalCloseStreamTest < ActionDispatch::SystemTestCase
  parallelize(workers: 1)

  driven_by :selenium, using: :headless_chrome, screen_size: [1280, 900] do |options|
    options.add_argument("--no-sandbox")
    options.add_argument("--disable-dev-shm-usage")
    options.add_argument("--disable-gpu")
  end

  test "a blank title stays in the dialog and a save closes it with a toast" do
    visit "/demo/modals/note"
    assert_no_selector ".fp-toast-region"

    click_button "Write a note"
    assert_selector "#note-modal[aria-hidden='false']"
    assert_field "Title"
    assert_equal "1", lock_count

    click_button "Save"
    assert_selector "#note-modal[aria-hidden='false']", text: "Add a title."
    assert_no_text "Try again"

    click_link "Add a detail"
    assert_selector "button[aria-label='Back']"
    assert_equal 1, stack_length

    fill_in "Title", with: "Evening plans"
    click_button "Save"

    assert_selector "#note-modal.hidden", visible: :all, wait: 5
    assert_selector "#note-status", text: "Saved"
    assert_selector ".fp-toast-region", text: "Note saved"
    assert_equal 1, region_count
    assert_equal 1, toast_count
    assert_equal "write-note", focused_id
    assert_nil lock_count
    assert_not_equal "hidden", page.evaluate_script("document.body.style.overflow")
    assert_equal 0, stack_length

    click_button "Write a note"
    assert_selector "#note-modal[aria-hidden='false']"
    assert_no_selector "button[aria-label='Back']"
    fill_in "Title", with: "Morning pages"
    click_button "Save"

    assert_selector "#note-modal.hidden", visible: :all, wait: 5
    assert_equal 1, region_count
    assert_equal 2, toast_count
  end

  test "a server error shows the error panel inside the open dialog" do
    visit "/demo/modals/note"
    click_button "Write a note"
    assert_field "Title"

    click_link "This link fails"

    assert_selector "#note-modal[aria-hidden='false']", text: "Try again"
    assert_text "load this screen"
    assert_no_selector ".fp-toast-region"
    assert_selector "#note-status", text: "Not saved"
  end

  private

  def lock_count
    page.evaluate_script("document.body.dataset.flatPackModalLockCount || null")
  end

  def region_count
    page.evaluate_script("document.querySelectorAll('.fp-toast-region').length")
  end

  def toast_count
    page.evaluate_script("document.querySelectorAll('[data-controller=\"flat-pack--toast\"]').length")
  end

  def focused_id
    page.evaluate_script("document.activeElement && document.activeElement.id")
  end

  def stack_length
    page.evaluate_script(<<~JS)
      (function () {
        var modal = document.getElementById("note-modal")
        if (!modal || !window.Stimulus) return -1
        var nav = window.Stimulus.getControllerForElementAndIdentifier(modal, "flat-pack--navigable")
        return nav ? nav.stack.length : -1
      })()
    JS
  end
end
