# frozen_string_literal: true

require "test_helper"

class CoverOverlapTest < ActionDispatch::SystemTestCase
  parallelize(workers: 1)

  driven_by :selenium, using: :headless_chrome, screen_size: [1280, 900] do |options|
    options.add_argument("--no-sandbox")
    options.add_argument("--disable-dev-shm-usage")
    options.add_argument("--disable-gpu")
  end

  COVER_IDS = %w[
    cover-standalone-photo
    cover-standalone-fallback
    cover-card-photo
    cover-card-fallback
    cover-card-start
    cover-card-end
  ].freeze

  AVATAR_OFFSETS = {
    "h-6 w-6" => [-12, "1.5rem"],
    "h-8 w-8" => [-16, "2rem"],
    "h-10 w-10" => [-20, "2.5rem"],
    "h-12 w-12" => [-24, "3rem"],
    "h-16 w-16" => [-32, "4rem"],
    "h-24 w-24" => [-48, "6rem"]
  }.freeze

  test "the emblem bottom is the cover bottom and the emblem still straddles the banner" do
    visit "/demo/cover"

    COVER_IDS.each do |id|
      box = overlap_box("##{id} .fp-cover")
      assert_in_delta 0, box.fetch("deadBelowEmblem"), 1, id
      assert_in_delta 0, box.fetch("centerDelta"), 1, id
      assert_in_delta 96, box.fetch("emblemHeight"), 1, id
      assert_in_delta(-48, box.fetch("dockMarginTop"), 1, id)
      assert box.fetch("emblemTopInsideBanner"), id
      assert_includes box.fetch("ringShadow"), "0px 0px 0px 4px"
      assert_equal "visible", box.fetch("coverOverflow"), id
      assert_equal "hidden", box.fetch("bannerOverflow"), id
    end

    %w[cover-card-photo cover-card-fallback cover-card-start cover-card-end].each do |id|
      box = overlap_box("##{id} .fp-cover")
      assert_equal "visible", box.fetch("cardOverflow"), id
      assert_operator box.fetch("emblemTop"), :>=, box.fetch("cardTop") - 1, id
    end

    start = overlap_box("#cover-card-start .fp-cover")
    center = overlap_box("#cover-card-photo .fp-cover")
    ending = overlap_box("#cover-card-end .fp-cover")
    assert_in_delta start.fetch("padStart"), start.fetch("emblemLeft") - start.fetch("coverLeft"), 1
    assert_in_delta center.fetch("coverCenter"), center.fetch("emblemCenter"), 1
    assert_in_delta ending.fetch("padEnd"), ending.fetch("coverRight") - ending.fetch("emblemRight"), 1
  end

  test "avatar sizes set the overlap offset and a cover style overrides them" do
    visit "/demo/cover"

    offsets = page.evaluate_script(<<~JS)
      (function() {
        var cover = document.querySelector("#cover-standalone-fallback .fp-cover");
        var emblem = cover.querySelector(".fp-cover__ring").firstElementChild;
        var sizes = #{AVATAR_OFFSETS.keys.to_json};
        return sizes.map(function(pair) {
          emblem.className = pair;
          return {
            classes: pair,
            marginTop: parseFloat(getComputedStyle(cover.querySelector(".fp-cover__dock")).marginTop)
          };
        });
      })()
    JS

    AVATAR_OFFSETS.each_with_index do |(classes, (margin, _height)), index|
      assert_equal classes, offsets.fetch(index).fetch("classes")
      assert_in_delta margin, offsets.fetch(index).fetch("marginTop"), 1, classes
    end

    custom = page.evaluate_script(<<~JS)
      (function() {
        var cover = document.querySelector("#cover-standalone-photo .fp-cover");
        var emblem = cover.querySelector(".h-24");
        cover.style.setProperty("--fp-cover-overlap-offset", "-1rem");
        var banner = cover.querySelector(".fp-cover__banner").getBoundingClientRect();
        var emblemBox = emblem.getBoundingClientRect();
        var coverBox = cover.getBoundingClientRect();
        return {
          deadBelowEmblem: coverBox.bottom - emblemBox.bottom,
          centerDelta: ((emblemBox.top + emblemBox.bottom) / 2) - banner.bottom
        };
      })()
    JS

    assert_in_delta 0, custom.fetch("deadBelowEmblem"), 1
    assert_in_delta 32, custom.fetch("centerDelta"), 1
  end

  private

  def overlap_box(selector)
    page.evaluate_script(<<~JS)
      (function() {
      var cover = document.querySelector(#{selector.to_json});
      var banner = cover.querySelector(".fp-cover__banner");
      var dock = cover.querySelector(".fp-cover__dock");
      var ring = cover.querySelector(".fp-cover__ring");
      var emblem = ring.querySelector(".h-24, .h-16, .h-12, .h-10, .h-8, .h-6") || ring.firstElementChild;
      var coverBox = cover.getBoundingClientRect();
      var bannerBox = banner.getBoundingClientRect();
      var emblemBox = emblem.getBoundingClientRect();
      var card = cover.closest(".fp-card");
      return {
        deadBelowEmblem: coverBox.bottom - emblemBox.bottom,
        centerDelta: ((emblemBox.top + emblemBox.bottom) / 2) - bannerBox.bottom,
        emblemHeight: emblemBox.height,
        emblemTop: emblemBox.top,
        emblemLeft: emblemBox.left,
        emblemRight: emblemBox.right,
        emblemCenter: (emblemBox.left + emblemBox.right) / 2,
        coverLeft: coverBox.left,
        coverRight: coverBox.right,
        coverCenter: (coverBox.left + coverBox.right) / 2,
        cardTop: card ? card.getBoundingClientRect().top : null,
        dockMarginTop: parseFloat(getComputedStyle(dock).marginTop),
        padStart: parseFloat(getComputedStyle(dock).paddingLeft),
        padEnd: parseFloat(getComputedStyle(dock).paddingRight),
        ringShadow: getComputedStyle(emblem).boxShadow,
        coverOverflow: getComputedStyle(cover).overflow,
        bannerOverflow: getComputedStyle(banner).overflow,
        cardOverflow: card ? getComputedStyle(card).overflow : null,
        emblemTopInsideBanner: emblemBox.top >= bannerBox.top - 1 && emblemBox.top < bannerBox.bottom
      };
      })()
    JS
  end
end
