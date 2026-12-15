# frozen_string_literal: true

module FlatPack
  module PageNavHelper
    REQUEST_KEY = "flat_pack.page_nav"
    SKIP_KEY = "flat_pack.page_nav.skip"

    def flat_pack_page_nav(**kwargs, &block)
      request.env[REQUEST_KEY] = FlatPack::PageNav::Spec.new(**kwargs, &block)
      nil
    end

    def flat_pack_skip_page_nav
      request.env[SKIP_KEY] = true
      nil
    end

    def flat_pack_page_nav_tag
      spec = page_nav_spec
      return if spec.nil?

      render(FlatPack::PageNav::Component.new(**component_kwargs_for(spec))) do |nav|
        spec.items.each { |item| replay_page_nav_item(nav, item) }
      end
    end

    private

    def component_kwargs_for(spec)
      kwargs = spec.to_component_kwargs
      anchor = spec.anchor_href
      return kwargs if anchor.blank?

      data = kwargs[:data].is_a?(Hash) ? kwargs[:data].dup : {}
      controller = data[:controller] || data["controller"]
      tokens = controller.to_s.split
      tokens << "flat-pack--return-to" unless tokens.include?("flat-pack--return-to")
      data[:controller] = tokens.join(" ")
      data[:flat_pack__return_to_anchor_value] = anchor
      kwargs.merge(data: data)
    end

    def page_nav_spec
      return if request.env[SKIP_KEY]

      stored = request.env[REQUEST_KEY]
      origin = FlatPack::ReturnTo.origin_url(controller)

      if stored
        stored.with_inbound_anchor(origin)
      elsif origin.present?
        FlatPack::PageNav::Spec.new(anchor_href: origin)
      end
    end

    def replay_page_nav_item(nav, item)
      case item.kind
      when :back
        nav.with_back(**item.options)
      when :close
        nav.with_close(**item.options)
      when :link
        nav.with_link(**item.options)
      when :action
        replay_page_nav_action(nav, item)
      when :html
        html = item.html
        nav.with_item { html }
      else
        raise ArgumentError, "Unknown page nav item: #{item.kind}"
      end
    end

    def replay_page_nav_action(nav, item)
      html = item.html
      if html.nil?
        nav.with_action(**item.options)
      else
        nav.with_action(**item.options) { html }
      end
    end
  end
end
