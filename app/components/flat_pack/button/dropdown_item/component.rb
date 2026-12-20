# frozen_string_literal: true

module FlatPack
  module Button
    module DropdownItem
      class Component < FlatPack::BaseComponent
        ICON_VARIANTS = IconOptions::VARIANTS
        ICON_STYLES = IconOptions::STYLES

        ICON_POSITIONS = %i[start end].freeze

        # Tailwind CSS scanning requires these classes to be present as string literals.
        # DO NOT REMOVE - These duplicates ensure CSS generation:
        # "flex" "min-w-0" "flex-1" "flex-col" "items-start" "gap-0.5"
        # "text-xs" "leading-snug" "text-[var(--surface-muted-content-color)]"
        LABEL_COLUMN = "flex min-w-0 flex-1 flex-col items-start gap-0.5"
        DESCRIPTION_CLASSES = "text-xs leading-snug text-[var(--surface-muted-content-color)]"

        BADGE_STYLES = {
          default: "border border-[var(--badge-default-border-color)] bg-[var(--badge-default-background-color)] text-[var(--badge-default-text-color)]",
          primary: "border border-[var(--badge-primary-border-color)] bg-[var(--badge-primary-background-color)] text-[var(--badge-primary-text-color)]",
          secondary: "border border-[var(--badge-secondary-border-color)] bg-[var(--badge-secondary-background-color)] text-[var(--badge-secondary-text-color)]",
          success: "border border-[var(--badge-success-border-color)] bg-[var(--badge-success-background-color)] text-[var(--badge-success-text-color)]",
          warning: "border border-[var(--badge-warning-border-color)] bg-[var(--badge-warning-background-color)] text-[var(--badge-warning-text-color)]",
          danger: "border border-[var(--badge-danger-border-color)] bg-[var(--badge-danger-background-color)] text-[var(--badge-danger-text-color)]",
          info: "border border-[var(--badge-info-border-color)] bg-[var(--badge-info-background-color)] text-[var(--badge-info-text-color)]"
        }.freeze

        include FlatPack::Button::FormSubmit

        def initialize(
          text:,
          icon: nil,
          icon_variant: nil,
          icon_style: nil,
          badge: nil,
          badge_style: :primary,
          href: nil,
          url: nil,
          method: nil,
          params: nil,
          turbo: true,
          disabled: false,
          destructive: false,
          icon_position: :start,
          keep_open: false,
          description: nil,
          target: nil,
          rel: nil,
          copy_text: nil,
          **system_arguments
        )
          super(**system_arguments)
          @text = text
          @description = normalize_description!(description)
          @icon = icon
          @icon_variant = IconOptions.normalize_variant!(icon_variant)
          @icon_style = IconOptions.normalize_style!(icon_style)
          @badge = badge
          @badge_style = badge_style.to_sym
          @disabled = disabled
          @destructive = destructive
          @icon_position = icon_position.to_sym
          @keep_open = keep_open
          @turbo = turbo
          @params = params
          @target = target.presence
          @rel = rel.presence
          @copy_text = normalize_copy_text!(copy_text)
          assign_destination!(href, url, method)
          validate_copy_destination!

          validate_badge_style! if @badge
          validate_icon_position!
          validate_keep_open!
          FlatPack::Button::FormSubmit.validate_turbo!(@turbo)
          FlatPack::Button::FormSubmit.validate_params!(@params, url: @url)
          validate_method_needs_url!(method)
          @plain_actions = false
        end

        # Set by the parent dropdown while it renders a dialog panel.
        attr_writer :plain_actions
        attr_reader :rendered_icon

        def menu_row
          @menu_row ||= {
            divider: false,
            label: @text,
            href: @href,
            url: @url,
            method: @method,
            params: @params,
            turbo: @turbo,
            keep_open: @keep_open,
            icon: @icon,
            icon_position: @icon_position,
            icon_variant: @icon_variant,
            icon_style: @icon_style,
            destructive: @destructive,
            disabled: @disabled,
            description: @description,
            description_id: (@description.present? ? description_id : nil),
            target: @target,
            rel: resolved_rel,
            copy_text: @copy_text,
            data: collapse_data
          }
        end

        # Phone and overflow copies sit beside the desktop item, so they cannot
        # reuse that item's description id.
        def collapse_description_id
          return unless @description.present?

          @collapse_description_count = @collapse_description_count.to_i + 1
          "fp-dropdown-item-#{object_id}-collapse-#{@collapse_description_count}-description"
        end

        def call
          if @url
            render_submit_form(url: @url, method: @method, params: @params, turbo: @turbo) { render_button }
          elsif @href && !@disabled
            render_link
          else
            render_button
          end
        end

        private

        def render_link
          link_to @href, **item_attributes do
            item_content
          end
        end

        def render_button
          button_tag(**item_attributes) do
            item_content
          end
        end

        def item_content
          content = []
          content << item_icon if @icon && @icon_position == :start
          content << item_label
          content << content_tag(:span, @badge, class: badge_classes) if @badge
          content << item_icon if @icon && @icon_position == :end
          safe_join(content)
        end

        def item_label
          return content_tag(:span, @text, class: "flex-1") if @description.blank?

          content_tag(:span, class: LABEL_COLUMN) do
            safe_join([
              content_tag(:span, @text),
              content_tag(:span, @description, id: description_id, class: DESCRIPTION_CLASSES)
            ])
          end
        end

        def item_icon
          @rendered_icon ||= render(FlatPack::Shared::IconComponent.new(**item_icon_arguments))
        end

        def item_attributes
          attrs = {
            class: item_classes,
            tabindex: @disabled ? "-1" : "0",
            data: item_data
          }
          attrs[:role] = "menuitem" unless @plain_actions
          attrs[:type] = "submit" if @url
          attrs[:type] = "button" if copy_item? && !@url
          attrs[:disabled] = true if @disabled && !@href
          if @href && !@disabled
            attrs[:target] = @target if @target
            attrs[:rel] = resolved_rel if resolved_rel
          end
          describedby = item_describedby
          attrs[:aria] = {describedby: describedby} if describedby
          merge_attributes(**attrs)
        end

        def item_describedby
          describedby_tokens(
            aria_attributes[:describedby] || aria_attributes["describedby"],
            (@description.present? ? description_id : nil)
          ).presence
        end

        def description_id
          @description_id ||= "fp-dropdown-item-#{object_id}-description"
        end

        def item_data
          data = {flat_pack_dropdown_item: true}
          data[:flat_pack_dropdown_keep_open] = true if @keep_open
          merge_data_attributes(data, clipboard_data)
        end

        def collapse_data
          merge_data_attributes(data_attributes, clipboard_data).presence
        end

        def clipboard_data
          return {} unless copy_item?

          {
            controller: "flat-pack--clipboard",
            action: "click->flat-pack--clipboard#copy",
            flat_pack__clipboard_source_value: "text",
            flat_pack__clipboard_text_value: @copy_text,
            flat_pack__clipboard_feedback_value: "toast",
            flat_pack__clipboard_copied_announcement_value: fp_t("clipboard.copied"),
            flat_pack__clipboard_error_announcement_value: fp_t("clipboard.unable"),
            flat_pack__clipboard_empty_announcement_value: fp_t("clipboard.nothing")
          }
        end

        def copy_item?
          @copy_text.present?
        end

        def resolved_rel
          return @rel if @rel.present?
          return "noopener noreferrer" if @target == "_blank"

          nil
        end

        def item_icon_arguments
          arguments = IconOptions.component_arguments(
            name: @icon,
            size: :sm,
            icon_variant: @icon_variant,
            icon_style: @icon_style
          )
          return arguments unless @icon_position == :end

          # One utility, so a host class on this icon beats a kit rule.
          arguments.merge(class: [arguments[:class], "ms-auto"].compact.join(" "))
        end

        def item_classes
          base_classes = [
            "flex items-center gap-[var(--dropdown-item-gap)]",
            "w-full",
            "px-[var(--dropdown-item-padding-x)] py-[var(--dropdown-item-padding-y)]",
            "text-sm",
            "text-left",
            "rounded-[var(--dropdown-item-radius)]",
            "transition-colors duration-base",
            "focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-inset focus-visible:ring-ring"
          ]

          if @disabled
            base_classes << "opacity-50 cursor-not-allowed"
          elsif @destructive
            base_classes << "text-danger-text-color"
            base_classes << "hover:bg-danger-background-color/10"
          else
            base_classes << "text-[var(--surface-content-color)]"
            base_classes << "hover:bg-[var(--surface-muted-background-color)]"
            base_classes << "cursor-pointer"
          end

          classes(*base_classes)
        end

        def badge_classes
          classes(
            "inline-flex items-center justify-center min-w-[1.25rem] h-5 px-1.5 fp-type-pill fp-type-size-sm rounded-[var(--badge-radius)]",
            BADGE_STYLES.fetch(@badge_style)
          )
        end

        def validate_badge_style!
          return if BADGE_STYLES.key?(@badge_style)

          raise ArgumentError, "Invalid badge_style: #{@badge_style}. Must be one of: #{BADGE_STYLES.keys.join(", ")}"
        end

        def validate_icon_position!
          return if ICON_POSITIONS.include?(@icon_position)

          raise ArgumentError, "Invalid icon_position: #{@icon_position.inspect}. Must be :start or :end."
        end

        def normalize_description!(description)
          validate_text_option!(description, name: :description)
          description.presence
        end

        def validate_keep_open!
          return if @keep_open == true || @keep_open == false

          raise ArgumentError, "Invalid keep_open: #{@keep_open.inspect}. Must be true or false."
        end

        def normalize_copy_text!(copy_text)
          validate_text_option!(copy_text, name: :copy_text)
          copy_text.presence
        end

        def validate_copy_destination!
          return unless copy_item?
          return if @href.blank? && @url.blank?

          raise ArgumentError, "Pass copy_text: or href:/url:, not both."
        end

        def assign_destination!(href, url, method)
          if href && url
            raise ArgumentError, "Pass href: or url:, not both. href: navigates. url: submits a form."
          end

          if href
            @href = FlatPack::AttributeSanitizer.sanitize_url(href)
            raise ArgumentError, FormSubmit::UNSAFE_URL if @href.blank?

            @url = nil
            @method = nil
          elsif url
            @url = FlatPack::AttributeSanitizer.sanitize_url(url)
            raise ArgumentError, FormSubmit::UNSAFE_URL if @url.blank?

            @href = nil
            @method = FormSubmit.normalize_method(method)
          else
            @href = nil
            @url = nil
            @method = nil
          end
        end

        def validate_method_needs_url!(method)
          return if @url.present? || method.nil?

          raise ArgumentError, "method: needs url:."
        end
      end
    end
  end
end
