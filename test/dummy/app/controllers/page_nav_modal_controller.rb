# frozen_string_literal: true

class PageNavModalController < ApplicationController
  MODAL_ID = "weekender-modal"

  def show
  end

  def header
  end

  def list
    render layout: false
  end

  def kit
    render layout: false
  end

  def packed
    render layout: false
  end

  def solid
    render layout: false
  end
end
