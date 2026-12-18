class ItemsController < ApplicationController
  def index
    @categories = Item.distinct.order(:category).pluck(:category)
    @kind = params[:kind] if Item::KINDS.include?(params[:kind])
    @status = params[:status] if Item::STATUSES.include?(params[:status])
    @category = params[:category] if @categories.include?(params[:category])
    @query = params[:q].to_s.strip

    @items = Item.includes(:user, :claims).newest_first
    if @query.present?
      pattern = "%#{ActiveRecord::Base.sanitize_sql_like(@query, "!")}%"
      @items = @items.where(
        "title LIKE :q ESCAPE '!' OR description LIKE :q ESCAPE '!' " \
        "OR category LIKE :q ESCAPE '!' OR location LIKE :q ESCAPE '!'",
        q: pattern
      )
    end
    @items = @items.where(kind: @kind) if @kind
    @items = @items.where(status: @status) if @status
    @items = @items.where(category: @category) if @category

    @open_items_count = Item.where(status: "open").count
    @items_count = Item.count
  end
end
