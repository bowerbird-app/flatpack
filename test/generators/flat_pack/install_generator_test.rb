# frozen_string_literal: true

require "test_helper"
require "tmpdir"
require "fileutils"
require "pathname"
require "generators/flat_pack/install_generator"

module FlatPack
  module Generators
    class InstallGeneratorTest < ActiveSupport::TestCase
      test "add_stylesheet_import injects stylesheet_link_tags into layout and is idempotent" do
        with_temp_rails_root do |tmp_root|
          layouts_dir = tmp_root.join("app/views/layouts")
          FileUtils.mkdir_p(layouts_dir)
          layout = layouts_dir.join("application.html.erb")
          layout.write("<html><head></head><body></body></html>\n")

          generator = build_generator
          generator.add_stylesheet_import
          generator.add_stylesheet_import

          content = layout.read
          assert_equal 1, content.scan('stylesheet_link_tag "flat_pack/variables"').length
          assert_equal 1, content.scan('stylesheet_link_tag "flat_pack/application"').length
          assert_equal 1, content.scan('stylesheet_link_tag "flat_pack/rich_text"').length
        end
      end

      test "add_stylesheet_import prints manual instructions when layout is missing" do
        with_temp_rails_root do |_tmp_root|
          generator = build_generator
          output = capture_io { generator.add_stylesheet_import }.first
          assert_includes output, "flat_pack/variables"
          assert_includes output, "flat_pack/application"
          assert_includes output, "flat_pack/rich_text"
        end
      end

      test "configure_importmap appends pin config once" do
        with_temp_rails_root do |tmp_root|
          config_dir = tmp_root.join("config")
          FileUtils.mkdir_p(config_dir)
          importmap = config_dir.join("importmap.rb")
          importmap.write("pin 'application'\n")

          generator = build_generator
          generator.configure_importmap
          generator.configure_importmap

          content = importmap.read
          assert_equal 2, content.scan("pin_all_from FlatPack::Engine.root.join").length
          assert_includes content, "controllers/flat_pack"
          assert_includes content, "flat_pack/local_time"
          assert_includes content, "flat_pack/copy"
          assert_includes content, "flat_pack/clipboard"
          assert_includes content, "flat_pack/focus_trap"
          assert_includes content, "flat_pack/click_outside"
          assert_includes content, "flat_pack/positioning"
          assert_includes content, "flat_pack/remote_query"
          assert_includes content, "flat_pack/reorder_items"
          assert_includes content, "preload: false"
          tiptap_pins = content.lines.grep(/pin "@tiptap\//)
          assert_operator tiptap_pins.size, :>, 0
          tiptap_pins.each do |line|
            assert_includes line, "preload: false"
          end
          core_pin = tiptap_pins.find { |line| line.include?('pin "@tiptap/core"') }
          image_pin = tiptap_pins.find { |line| line.include?('pin "@tiptap/extension-image"') }
          version = "#" + "{TIPTAP_VERSION}"
          assert_includes core_pin, "#" + "{TIPTAP_CORE_DEPS}"
          assert_includes image_pin, "#" + "{TIPTAP_EXTENSION_DEPS}"
          assert_includes content, %(TIPTAP_EXTENSION_DEPS = "?deps=@tiptap/core@#{version},@tiptap/pm@#{version}")
          refute_includes content, "?external="
        end
      end

      test "configure_importmap backfills local time and copy pins when controllers are configured" do
        with_temp_rails_root do |tmp_root|
          config_dir = tmp_root.join("config")
          FileUtils.mkdir_p(config_dir)
          importmap = config_dir.join("importmap.rb")
          importmap.write(<<~RUBY)
            pin_all_from FlatPack::Engine.root.join("app/javascript/flat_pack/controllers"), under: "controllers/flat_pack", to: "flat_pack/controllers", preload: false
          RUBY

          generator = build_generator
          generator.configure_importmap
          generator.configure_importmap

          content = importmap.read
          assert_equal 1, content.scan('pin "flat_pack/local_time"').length
          assert_equal 1, content.scan('pin "flat_pack/copy"').length
          assert_equal 1, content.scan('pin "flat_pack/clipboard"').length
          assert_equal 1, content.scan('pin "flat_pack/focus_trap"').length
          assert_equal 1, content.scan('pin "flat_pack/click_outside"').length
          assert_equal 1, content.scan('pin "flat_pack/positioning"').length
          assert_equal 1, content.scan('pin "flat_pack/remote_query"').length
          assert_equal 1, content.scan('pin "flat_pack/reorder_items"').length
        end
      end

      test "configure_local_time_initializer appends initializer once" do
        with_temp_rails_root do |tmp_root|
          javascript_dir = tmp_root.join("app/javascript")
          FileUtils.mkdir_p(javascript_dir)
          application_js = javascript_dir.join("application.js")
          application_js.write("import \"controllers\"\n")

          generator = build_generator
          generator.configure_local_time_initializer
          generator.configure_local_time_initializer

          content = application_js.read
          assert_equal 1, content.scan("flat_pack/local_time").length
          assert_includes content, "DOMContentLoaded"
          assert_includes content, "turbo:load"
        end
      end

      test "configure_stimulus_controllers adds lazy loader once" do
        with_temp_rails_root do |tmp_root|
          controllers_dir = tmp_root.join("app/javascript/controllers")
          FileUtils.mkdir_p(controllers_dir)
          index_js = controllers_dir.join("index.js")
          index_js.write("import { application } from \"controllers/application\"\n")

          generator = build_generator
          generator.configure_stimulus_controllers
          generator.configure_stimulus_controllers

          content = index_js.read
          assert_equal 1, content.scan('lazyLoadControllersFrom("controllers", application)').length
          assert_includes content, "lazyLoadControllersFrom"
        end
      end

      test "show_next_steps Button example uses text and style" do
        generator = build_generator
        output = capture_io { generator.show_next_steps }.first

        assert_includes output, "text:"
        assert_includes output, "style:"
        refute_includes output, "label:"
        refute_includes output, "scheme:"
      end

      test "ensure_lazy_stimulus_loader_import merges into existing import" do
        generator = build_generator
        content = 'import { eagerLoadControllersFrom } from "@hotwired/stimulus-loading"\n'

        updated = generator.send(:ensure_lazy_stimulus_loader_import, content)

        assert_includes updated, "lazyLoadControllersFrom"
        assert_includes updated, "eagerLoadControllersFrom"
      end

      private

      def build_generator
        InstallGenerator.new([], {}, destination_root: Dir.mktmpdir("flatpack-generator-destination"))
      end

      def with_temp_rails_root
        Dir.mktmpdir("flatpack-install-generator") do |tmpdir|
          temp_root = Pathname.new(tmpdir)
          original_root_method = Rails.method(:root)

          Rails.singleton_class.send(:define_method, :root) { temp_root }
          yield temp_root
        ensure
          Rails.singleton_class.send(:define_method, :root) { original_root_method.call }
        end
      end
    end
  end
end
