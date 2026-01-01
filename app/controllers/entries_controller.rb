class EntriesController < ApplicationController
  def index
    @entries = Entry.latest
    @entry = Entry.new
  end

  def create
    @entry = Entry.new(params.expect(entry: %i[name message]))
    if @entry.save
      redirect_to root_path, notice: "Thanks for signing the guestbook."
    else
      @entries = Entry.latest
      render :index, status: :unprocessable_content
    end
  end
end
