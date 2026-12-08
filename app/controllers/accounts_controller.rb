class AccountsController < ApplicationController
  before_action :authenticate_user!

  def show
    @drafts = current_user.articles.where(published_at: nil).order(updated_at: :desc)
  end
end
