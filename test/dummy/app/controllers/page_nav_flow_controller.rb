# frozen_string_literal: true

class PageNavFlowController < ApplicationController
  include FlatPack::ReturnTo

  def show
  end

  def next_screen
  end

  def done
  end

  def create
    redirect_to demo_page_nav_carry_done_path
  end

  def close
    redirect_to_return_to(fallback: demo_page_nav_carry_path)
  end

  def code
    render :code, status: :created
  end

  def code_check
    render :code_check, status: :unprocessable_entity
  end
end
