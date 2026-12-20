# frozen_string_literal: true

module Demo
  class PageTransitionsController < ApplicationController
    def show
      wait = params[:wait].to_f
      sleep(wait) if wait.positive? && wait <= 3
      @shell = %w[page sidebar].include?(params[:shell]) ? params[:shell] : "page"
      @loader = %w[default custom].include?(params[:loader]) ? params[:loader] : nil
      @story = params[:story].presence || "Harbour"
      @note = params[:note].presence || "The tide is in."
      render layout: "fullpage"
    end
  end
end
