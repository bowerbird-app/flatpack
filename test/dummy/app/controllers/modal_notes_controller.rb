# frozen_string_literal: true

class ModalNotesController < ApplicationController
  MODAL_ID = "note-modal"

  def show
  end

  def edit
    render_screen("edit")
  end

  def detail
    render_screen("detail")
  end

  def update
    screen = screen_name
    title = params.dig(:note, :title).to_s.strip
    if title.blank?
      render_screen(screen, field_title: title, error: "Add a title.", status: :unprocessable_entity)
      return
    end

    render turbo_stream: [
      turbo_stream.replace(
        "note-status",
        render_to_string(
          FlatPack::Badge::Component.new(id: "note-status", text: "Saved", style: :success)
        )
      ),
      turbo_stream.flat_pack_modal_close(MODAL_ID, toast: {text: "Note saved", style: :success})
    ]
  end

  def broken
    head :internal_server_error
  end

  private

  def render_screen(screen, field_title: nil, error: nil, status: :ok)
    @screen = screen
    @title = (screen == "detail") ? "Add a detail" : "Write a note"
    @field_title = field_title
    @error = error
    render :edit, layout: false, status: status, formats: [:html]
  end

  def screen_name
    (params[:screen].to_s == "detail") ? "detail" : "edit"
  end
end
