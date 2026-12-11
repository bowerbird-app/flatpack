# frozen_string_literal: true

class ReturnToPolicyController < ApplicationController
  before_action :delete_return_to, only: :stripped
  before_action :rewrite_return_to, only: :rewritten

  def plain
    redirect_to "/demo/page_nav/carry/done"
  end

  def stripped
    redirect_to "/demo/page_nav/carry/done"
  end

  def rewritten
    redirect_to "/demo/page_nav/carry/done"
  end

  private

  def delete_return_to
    params.delete(:return_to)
  end

  def rewrite_return_to
    params[:return_to] = "/demo/forms"
  end
end
