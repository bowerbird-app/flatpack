# frozen_string_literal: true

require "test_helper"

module FlatPack
  class PhoneCountriesTest < ActiveSupport::TestCase
    test "ships a unique ISO alpha-2 list with dial codes" do
      countries = PhoneCountries.all
      codes = countries.map(&:code)

      assert_operator countries.size, :>=, 245
      assert_equal codes.uniq, codes
      codes.each do |code|
        assert_match(/\A[A-Z]{2}\z/, code)
      end
      countries.each do |country|
        assert_predicate country.name, :present?
        assert_match(/\A\d{1,6}\z/, country.dial)
      end
    end

    test "finds known countries by code" do
      australia = PhoneCountries.find("au")

      assert_equal "AU", australia.code
      assert_equal "Australia", australia.name
      assert_equal "61", australia.dial
      assert_equal "1", PhoneCountries.find("US").dial
      assert_equal "44", PhoneCountries.find("GB").dial
      assert_equal "64", PhoneCountries.find("NZ").dial
      assert_nil PhoneCountries.find("ZZ")
    end
  end
end
