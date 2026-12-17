# frozen_string_literal: true

require "test_helper"

class SearchTrailingDemoTest < ActionDispatch::IntegrationTest
  test "search demo renders a scope menu and a filter count inside the field" do
    get "/demo/search"

    assert_response :success
    assert_select "#scope-search.fp-search--with-trailing select[name=scope] option", text: "All"
    assert_select "#scope-search .fp-search__query button[aria-label='Clear search']"
    assert_select "#scope-sm.fp-search--with-trailing"
    assert_select "#scope-md.fp-search--with-trailing"
    assert_select "#scope-lg.fp-search--with-trailing"
    assert_select "#scope-round.fp-search--round.fp-search--with-trailing"
    assert_select "#scope-open.fp-search--collapsible.fp-search--with-trailing[data-fp-collapsed=false]"
    assert_select "#scope-collapsed.fp-search--collapsible.fp-search--with-trailing[data-fp-collapsed=true] button.fp-search__toggle"
    assert_select "#filter-search .fp-search__trailing button", text: /Filters/
    assert_select "#filter-search .fp-search__trailing", text: /Filters/
    assert_select "#search-filters", text: /In stock/
    assert_select "#default-field-search.fp-search--with-trailing", count: 0
  end
end
