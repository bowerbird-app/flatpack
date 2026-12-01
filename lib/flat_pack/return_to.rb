# frozen_string_literal: true

require "uri"

module FlatPack
  # Carries a same-origin `return_to` across one redirect.
  #
  # `origin_url` and the middleware both pass the parameter through
  # `url_from`. A blank value, another host, a protocol-relative URL,
  # and a non-path such as `javascript:` are dropped.
  module ReturnTo
    extend ActiveSupport::Concern

    class Middleware
      def initialize(app)
        @app = app
      end

      def call(env)
        status, headers, body = @app.call(env)
        updated = ReturnTo.carry_on_redirect(env, status, headers)
        return [status, headers, body] if updated.nil?

        [status, updated, body]
      end
    end

    # `url_from` lives on a controller. The middleware has a request, so
    # this stands in for the host check and nothing else.
    class UrlFrom
      include ActionController::Redirecting

      def initialize(request)
        @request = request
      end

      attr_reader :request
    end

    def self.origin_url(controller)
      safe_url(controller.request, controller.params[:return_to])
    end

    def self.safe_url(request, raw)
      return if !raw.is_a?(String) || raw.blank?

      UrlFrom.new(request).url_from(raw)
    end

    def self.carry_on_redirect(env, status, headers)
      return unless redirect?(status)

      location = read_header(headers, "location")
      return if location.blank?

      request = ActionDispatch::Request.new(env)
      anchor = safe_url(request, request.params["return_to"])
      return if anchor.blank?
      return unless same_origin?(request, location)
      return if query_key?(location, "return_to")
      return if same_path?(location, anchor)

      replace_header(headers, "location", add_query(location, "return_to", anchor))
    end

    def self.same_origin?(request, location)
      text = location.to_s
      return false if text.blank? || text.include?("\\") || text.start_with?("//")

      uri = URI.parse(text)
      scheme = uri.scheme&.downcase
      return false if scheme && scheme != "http" && scheme != "https"
      return true if uri.host.nil?

      uri.host.casecmp?(request.host.to_s) && uri.port == request.port
    rescue URI::InvalidURIError, ArgumentError
      false
    end

    def self.same_path?(left, right)
      left_path = path_only(left)
      right_path = path_only(right)
      left_path.present? && left_path == right_path
    end

    def flat_pack_return_to
      ReturnTo.origin_url(self)
    end

    def redirect_to_return_to(fallback:)
      raise ArgumentError, "fallback is required" if fallback.blank?

      redirect_to(flat_pack_return_to.presence || fallback)
    end

    def self.redirect?(status)
      code = status.to_i
      (300..399).cover?(code) && code != 304
    end

    def self.path_only(value)
      path = URI.parse(value.to_s).path.to_s
      path = "/#{path}" unless path.start_with?("/")
      stripped = path.sub(%r{/+\z}, "")
      stripped.empty? ? "/" : stripped
    rescue URI::InvalidURIError
      nil
    end

    def self.query_key?(location, key)
      pairs = URI.decode_www_form(URI.parse(location.to_s).query.to_s)
      pairs.any? { |name, _value| name == key }
    rescue URI::InvalidURIError, ArgumentError
      true
    end

    def self.add_query(location, key, value)
      uri = URI.parse(location.to_s)
      pairs = URI.decode_www_form(uri.query.to_s)
      pairs << [key, value]
      uri.query = URI.encode_www_form(pairs)
      uri.to_s
    end

    def self.read_header(headers, name)
      pair = headers.find { |key, _value| key.to_s.casecmp?(name) }
      pair&.last
    end

    def self.replace_header(headers, name, value)
      updated = headers.dup
      key = updated.keys.find { |entry| entry.to_s.casecmp?(name) } || name
      updated[key] = value
      updated
    end

    private_class_method :redirect?, :path_only, :query_key?, :add_query, :read_header, :replace_header
  end
end
