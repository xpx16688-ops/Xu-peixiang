class ItemsController < ApplicationController
  def index
    @categories = Item.distinct.order(:category).pluck(:category)
    @kind = params[:kind] if Item::KINDS.include?(params[:kind])
    @status = params[:status] if Item::STATUSES.include?(params[:status])
    @category = params[:category] if @categories.include?(params[:category])
    @query = params[:q].to_s.strip

    @items = Item.includes(:user, :claims).newest_first
    @items = @items.where(
      "title LIKE :q OR description LIKE :q OR category LIKE :q OR location LIKE :q",
      q: "%#{ActiveRecord::Base.sanitize_sql_like(@query)}%"
    ) if @query.present?
    @items = @items.where(kind: @kind) if @kind
    @items = @items.where(status: @status) if @status
    @items = @items.where(category: @category) if @category

    @open_items_count = Item.where(status: "open").count
    @items_count = Item.count
  end
end
