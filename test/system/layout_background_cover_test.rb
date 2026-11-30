# frozen_string_literal: true

require "test_helper"

class LayoutBackgroundCoverTest < ActionDispatch::SystemTestCase
  parallelize(workers: 1)

  driven_by :selenium, using: :headless_chrome, screen_size: [1280, 800] do |options|
    options.add_argument("--no-sandbox")
    options.add_argument("--disable-dev-shm-usage")
    options.add_argument("--disable-gpu")
  end

  test "a tall page layout keeps the photo behind the bottom of the page" do
    visit "/demo/page_layout?variant=float"
    stretch_and_scroll("window")

    cover = photo_cover
    assert_photo_covers_shell(cover)
    assert_operator cover.fetch("scrollY"), :>, cover.fetch("viewHeight")
    assert_operator cover.fetch("photoHeight"), :>, cover.fetch("viewHeight") + 100
    assert_operator cover.fetch("photoTop"), :<=, 1
    assert_operator cover.fetch("photoBottom"), :>=, cover.fetch("viewHeight") - 1
  end

  test "sidebar page scroll keeps the photo behind the bottom of the page" do
    visit "/demo/sidebar_layout?background=1&floating=1&scroll=page"
    stretch_and_scroll("window")

    cover = photo_cover
    assert_photo_covers_shell(cover)
    assert_operator cover.fetch("scrollY"), :>, cover.fetch("viewHeight")
    assert_operator cover.fetch("photoHeight"), :>, cover.fetch("viewHeight") + 100
    assert_operator cover.fetch("photoTop"), :<=, 1
    assert_operator cover.fetch("photoBottom"), :>=, cover.fetch("viewHeight") - 1
    assert_equal "fixed", cover.fetch("drawerPosition")
  end

  test "sidebar pane scroll keeps the photo on the visible shell" do
    visit "/demo/sidebar_layout?background=1&floating=1"
    stretch_and_scroll("pane")

    cover = photo_cover
    assert_photo_covers_shell(cover)
    assert_operator cover.fetch("scrollY"), :<=, 1
    assert_operator cover.fetch("paneScrollTop"), :>, cover.fetch("viewHeight")
    assert_operator cover.fetch("paneScrollHeight"), :>, cover.fetch("paneClientHeight") + cover.fetch("viewHeight")
    assert_operator cover.fetch("shellHeight"), :<, cover.fetch("paneScrollHeight")
    assert_operator cover.fetch("photoTop"), :<=, cover.fetch("paneTop") + 1
    assert_operator cover.fetch("photoBottom"), :>=, cover.fetch("paneBottom") - 1
    assert_equal "fixed", cover.fetch("drawerPosition")
  end

  private

  def stretch_and_scroll(mode)
    page.execute_script(<<~JS, mode)
      const mode = arguments[0]
      const shell = document.querySelector("[data-flat-pack-layout-background]")
      const pane = shell.querySelector("[data-flat-pack-layout-main] .fp-pane-scroll")
      const host = mode === "pane" ? pane : shell.querySelector("main, [data-flat-pack-layout-main] > :last-child")
      const spacer = document.createElement("p")
      spacer.id = "layout-background-tall"
      spacer.textContent = "Still on the photo."
      spacer.style.margin = "0"
      spacer.style.height = "180vh"
      host.appendChild(spacer)
      if (mode === "pane") {
        pane.scrollTop = pane.scrollHeight
      } else {
        window.scrollTo(0, document.documentElement.scrollHeight)
      }
    JS
  end

  def photo_cover
    page.evaluate_script(<<~JS)
      (() => {
        const shell = document.querySelector("[data-flat-pack-layout-background]")
        const photo = shell.querySelector(":scope > .fp-backdrop")
        const pane = shell.querySelector("[data-flat-pack-layout-main] .fp-pane-scroll")
        const drawer = shell.querySelector(":scope > [data-flat-pack--sidebar-layout-target='backdrop']")
        const shellBox = shell.getBoundingClientRect()
        const photoBox = photo.getBoundingClientRect()
        const paneBox = pane ? pane.getBoundingClientRect() : null
        return {
          position: getComputedStyle(photo).position,
          shellPosition: getComputedStyle(shell).position,
          drawerPosition: drawer ? getComputedStyle(drawer).position : null,
          shellTop: shellBox.top,
          shellBottom: shellBox.bottom,
          shellLeft: shellBox.left,
          shellRight: shellBox.right,
          shellHeight: shellBox.height,
          photoTop: photoBox.top,
          photoBottom: photoBox.bottom,
          photoLeft: photoBox.left,
          photoRight: photoBox.right,
          photoHeight: photoBox.height,
          paneTop: paneBox ? paneBox.top : null,
          paneBottom: paneBox ? paneBox.bottom : null,
          paneScrollTop: pane ? pane.scrollTop : 0,
          paneScrollHeight: pane ? pane.scrollHeight : 0,
          paneClientHeight: pane ? pane.clientHeight : 0,
          scrollY: window.scrollY,
          viewHeight: window.innerHeight
        }
      })()
    JS
  end

  def assert_photo_covers_shell(cover)
    assert_equal "relative", cover.fetch("shellPosition")
    assert_equal "absolute", cover.fetch("position")
    assert_in_delta cover.fetch("shellTop"), cover.fetch("photoTop"), 2
    assert_in_delta cover.fetch("shellBottom"), cover.fetch("photoBottom"), 2
    assert_in_delta cover.fetch("shellLeft"), cover.fetch("photoLeft"), 2
    assert_in_delta cover.fetch("shellRight"), cover.fetch("photoRight"), 2
  end
end
