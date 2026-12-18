# frozen_string_literal: true

module Demo
  class PageTransitionsController < ApplicationController
    def show
      wait = params[:wait].to_f
      sleep(wait) if wait.positive? && wait <= 2
      @shell = %w[page sidebar].include?(params[:shell]) ? params[:shell] : "page"
      @story = params[:story].presence || "Harbour"
      @note = params[:note].presence || "The tide is in."
      render layout: "fullpage"
    end
  end
end
