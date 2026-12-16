# frozen_string_literal: true

module FlatPack
  module Shared
    # Outer box for ColorSwatch, FontSwatch, and RadioGroup :swatches.
    # sm/md/lg share --button-round-size-* with a round icon-only Button.
    # xs stays on the Avatar xs box. Button :xs is a different token.
    module SwatchSize
      # Tailwind CSS scanning requires these classes as string literals.
      # DO NOT REMOVE:
      # "h-6" "w-6"
      # "h-[var(--button-round-size-sm)]" "w-[var(--button-round-size-sm)]"
      # "h-[var(--button-round-size-md)]" "w-[var(--button-round-size-md)]"
      # "h-[var(--button-round-size-lg)]" "w-[var(--button-round-size-lg)]"
      BOX_CLASSES = {
        xs: "h-6 w-6",
        sm: "h-[var(--button-round-size-sm)] w-[var(--button-round-size-sm)]",
        md: "h-[var(--button-round-size-md)] w-[var(--button-round-size-md)]",
        lg: "h-[var(--button-round-size-lg)] w-[var(--button-round-size-lg)]"
      }.freeze

      FALLBACK_STYLES = {
        xs: "width: 1.5rem; height: 1.5rem",
        sm: "width: var(--button-round-size-sm); height: var(--button-round-size-sm)",
        md: "width: var(--button-round-size-md); height: var(--button-round-size-md)",
        lg: "width: var(--button-round-size-lg); height: var(--button-round-size-lg)"
      }.freeze
    end
  end
end
