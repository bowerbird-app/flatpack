# frozen_string_literal: true

require "test_helper"

class TiptapAddonImportTest < ActionDispatch::SystemTestCase
  parallelize(workers: 1)
  Capybara.default_max_wait_time = 20

  driven_by :selenium, using: :headless_chrome, screen_size: [1280, 900] do |options|
    options.add_argument("--no-sandbox")
    options.add_argument("--disable-dev-shm-usage")
    options.add_argument("--disable-gpu")
  end

  test "eager and import-only addons mount and a bad import does not block the editor" do
    visit "/demo/forms/text_area"

    assert_selector "#gallery-body img[alt='Demo addon image']"
    assert_selector "#lazy-highlight-body mark", text: "Loaded with the editor"

    result = page.evaluate_async_script(<<~JS)
      const done = arguments[0]
      const warnings = []
      const original = console.warn
      console.warn = (...args) => {
        warnings.push(args.map((arg) => String(arg && arg.message ? arg.message : arg)).join(" "))
        original.apply(console, args)
      }
      import("flat_pack/tiptap/addon_registry").then(async (registry) => {
        const failed = await registry.resolveTiptapAddons({
          opts: { addons: [{ name: "missing-addon", import: "flatpack-no-such-tiptap-addon" }] }
        })
        const remote = await registry.resolveTiptapAddons({
          opts: { addons: [{ name: "remote-addon", import: "https://example.com/addon.js" }] }
        })
        console.warn = original
        const cores = performance.getEntriesByType("resource")
          .map((entry) => entry.name)
          .filter((name) => name.includes("@tiptap/core@"))
        const coreModules = cores.filter((name) => name.includes("/core.mjs") || name.endsWith("/core.mjs"))
        done({
          warnings,
          failed: failed.extensions.length,
          remote: remote.extensions.length,
          lazyRegistered: registry.getRegisteredTiptapAddon("lazy-highlight") != null,
          eagerRegistered: registry.getRegisteredTiptapAddon("tiptap-image") != null,
          coreModules
        })
      }).catch((error) => {
        console.warn = original
        done({ error: String(error) })
      })
    JS

    assert_nil result["error"], result.inspect
    assert_equal 0, result["failed"]
    assert_equal 0, result["remote"]
    assert result["lazyRegistered"]
    assert result["eagerRegistered"]
    assert_match(/failed to import/, result["warnings"].join("\n"))
    assert_match(/bare specifier/, result["warnings"].join("\n"))
    assert_equal 1, result["coreModules"].uniq.size, result["coreModules"].inspect

    find("#lazy-highlight-body").send_keys(:end, "!")
    assert_selector "#lazy-highlight-body", text: "!"

    page.execute_script("Turbo.visit(window.location.pathname)")
    assert_selector "#gallery-body img[alt='Demo addon image']"
    assert_selector "#lazy-highlight-body mark", text: "Loaded with the editor"
  end
end
