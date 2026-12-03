import test from "node:test"
import assert from "node:assert/strict"
import {
  getRegisteredTiptapAddon,
  registerTiptapAddon,
  resolveTiptapAddons,
  unregisterTiptapAddon,
} from "../../app/javascript/flat_pack/tiptap/addon_registry.js"

function captureWarnings(run) {
  const warnings = []
  const original = console.warn
  console.warn = (...args) => {
    warnings.push(args.map((arg) => String(arg?.message || arg)).join(" "))
  }
  return Promise.resolve()
    .then(run)
    .finally(() => {
      console.warn = original
    })
    .then((resolved) => ({ resolved, warnings }))
}

test("an addon without import still resolves from the registry", async () => {
  registerTiptapAddon("eager-mark", { extensions: ["eager"] })

  try {
    const resolved = await resolveTiptapAddons({ opts: { addons: ["eager-mark"] } })
    assert.deepEqual(resolved.extensions, ["eager"])
  } finally {
    unregisterTiptapAddon("eager-mark")
  }
})

test("import registers an addon that was not loaded yet", async () => {
  unregisterTiptapAddon("lazy-probe")
  assert.equal(getRegisteredTiptapAddon("lazy-probe"), null)

  const specifier = new URL("./fixtures/tiptap_lazy_probe.js", import.meta.url).href
  const resolved = await resolveTiptapAddons({
    opts: { addons: [{ name: "lazy-probe", import: specifier, options: {} }] },
  })

  assert.deepEqual(resolved.extensions, ["from-import"])
  assert.ok(getRegisteredTiptapAddon("lazy-probe"))

  const again = await resolveTiptapAddons({
    opts: { addons: [{ name: "lazy-probe", import: specifier }] },
  })
  assert.deepEqual(again.extensions, ["from-import"])
  unregisterTiptapAddon("lazy-probe")
})

test("a failed import warns and skips that addon without dropping the rest", async () => {
  registerTiptapAddon("still-here", { extensions: ["ok"] })

  try {
    const { resolved, warnings } = await captureWarnings(() => resolveTiptapAddons({
      opts: {
        addons: [
          { name: "missing-addon", import: "flatpack-no-such-tiptap-addon" },
          "still-here",
        ],
      },
    }))

    assert.deepEqual(resolved.extensions, ["ok"])
    assert.equal(getRegisteredTiptapAddon("missing-addon"), null)
    assert.match(warnings.join("\n"), /failed to import "flatpack-no-such-tiptap-addon"/)
  } finally {
    unregisterTiptapAddon("still-here")
  }
})

test("a non-bare import specifier warns and skips the addon", async () => {
  for (const specifier of ["https://example.com/addon.js", "http://example.com/addon.js", "//cdn.example.com/addon.js", "./addon.js", "../addon.js"]) {
    const { resolved, warnings } = await captureWarnings(() => resolveTiptapAddons({
      opts: { addons: [{ name: "remote-addon", import: specifier }] },
    }))

    assert.deepEqual(resolved.extensions, [], specifier)
    assert.equal(getRegisteredTiptapAddon("remote-addon"), null)
    assert.match(warnings.join("\n"), /bare specifier/, specifier)
  }
})
