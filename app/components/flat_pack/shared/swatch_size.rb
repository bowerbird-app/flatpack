# frozen_string_literal: true

module FlatPack
  module Shared
    # Outer box for ColorSwatch, FontSwatch, and RadioGroup :swatches.
    # :lg shares --button-round-size-lg with a round icon-only Button.
    module SwatchSize
      # Tailwind CSS scanning requires these classes as string literals.
      # DO NOT REMOVE:
      # "h-6" "w-6" "h-8" "w-8" "h-10" "w-10"
      # "h-[var(--button-round-size-lg)]" "w-[var(--button-round-size-lg)]"
      BOX_CLASSES = {
        xs: "h-6 w-6",
        sm: "h-8 w-8",
        md: "h-10 w-10",
        lg: "h-[var(--button-round-size-lg)] w-[var(--button-round-size-lg)]"
      }.freeze

      FALLBACK_STYLES = {
        xs: "width: 1.5rem; height: 1.5rem",
        sm: "width: 2rem; height: 2rem",
        md: "width: 2.5rem; height: 2.5rem",
        lg: "width: var(--button-round-size-lg); height: var(--button-round-size-lg)"
      }.freeze
    end
  end
end
