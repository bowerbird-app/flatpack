# frozen_string_literal: true

require "test_helper"
require "open3"

module FlatPack
  class ModalStreamTest < ActiveSupport::TestCase
    test "node tests cover close toast region reuse and a missing modal" do
      test_file = FlatPack::Engine.root.join("test/javascript/modal_stream_test.js")
      stdout, status = Open3.capture2e("node", "--test", test_file.to_s)

      assert status.success?, stdout
    end

    test "toast text is plain and unknown keys are rejected" do
      safe = "<script>alert(1)</script>".html_safe
      options = ModalStream.toast_options(text: safe, style: :success)

      assert_equal "<script>alert(1)</script>", options[:text]
      refute options[:text].html_safe?
      assert_equal :success, options[:style]

      error = assert_raises(ArgumentError) do
        ModalStream.toast_options(text: "Saved", style: :success, timeout: 1)
      end
      assert_includes error.message, "Unknown toast keys: timeout"

      assert_raises(ArgumentError) { ModalStream.toast_options("Saved") }
      assert_raises(ArgumentError) { ModalStream.toast_options(text: "  ") }
    end
  end

  class ModalStreamHelperTest < ActionView::TestCase
    test "close without a toast renders an empty action" do
      html = streams.flat_pack_modal_close("note-modal")

      assert_includes html, 'action="flat_pack_modal_close"'
      assert_includes html, 'target="note-modal"'
      refute_includes html, "flat-pack--toast"
      refute_includes html, "fp-toast-region"
    end

    test "close with a toast uses the same markup as Toast" do
      toast = render(FlatPack::Toast::Component.new(text: "Note saved", style: :success))
      html = streams.flat_pack_modal_close("note-modal", toast: {text: "Note saved", style: :success})

      assert_includes html, toast
      assert_includes html, "flat-pack--toast"
    end

    test "toast text is escaped" do
      html = streams.flat_pack_modal_close(
        "note-modal",
        toast: {text: "<b>Note saved</b>".html_safe, style: :info}
      )

      assert_includes html, "&lt;b&gt;Note saved&lt;/b&gt;"
      refute_includes html, "<b>Note saved</b>"
    end

    test "a blank target is still a stream tag" do
      html = streams.flat_pack_modal_close(nil)

      assert_includes html, 'action="flat_pack_modal_close"'
      assert_includes html, 'target=""'
    end

    test "an invalid toast style raises" do
      assert_raises(ArgumentError) do
        streams.flat_pack_modal_close("note-modal", toast: {text: "Saved", style: :party})
      end
    end

    test "the stream action creates a region with the component classes" do
      region = render(FlatPack::Toasts::Region::Component.new)
      source = FlatPack::Engine.root.join("app/javascript/flat_pack/controllers/modal_stream.js").read

      assert_includes region, "fp-toast-region"
      assert_includes region, 'aria-live="polite"'
      assert_includes region, 'aria-atomic="false"'
      assert_includes source, "fp-toast-region"
      assert_includes source, 'region.setAttribute("aria-live", "polite")'
      assert_includes source, 'region.setAttribute("aria-atomic", "false")'
      region_classes = region[/class="([^"]+)"/, 1]
      assert_includes source, region_classes
    end

    private

    def streams
      @streams ||= Turbo::Streams::TagBuilder.new(note_view)
    end

    def note_view
      controller = ApplicationController.new
      controller.request = ActionDispatch::TestRequest.create
      controller.view_context
    end
  end
end
