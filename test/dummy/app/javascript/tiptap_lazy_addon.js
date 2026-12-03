import { Highlight } from "@tiptap/extension-highlight"
import { registerTiptapAddon } from "flat_pack/tiptap/addon_registry"

registerTiptapAddon("lazy-highlight", {
  extensions: ({ addonOptions }) => [
    Highlight.configure({
      ...addonOptions,
    }),
  ],
})
