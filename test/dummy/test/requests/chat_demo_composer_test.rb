# frozen_string_literal: true

require "test_helper"

class ChatDemoComposerTest < ActionDispatch::IntegrationTest
  test "chat demo field uses the composer radius" do
    get "/demo/chat/demo"

    assert_response :success
    field = css_select("textarea[name='chat[message]']").first
    assert field, "expected the chat demo composer field"
    classes = field["class"].to_s
    assert_includes classes, "rounded-[var(--chat-composer-radius)]"
    refute_includes classes, "rounded-lg"
    assert_select "[data-flat-pack--text-area-chat-value='true']"
  end
end
