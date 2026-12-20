class ItemsController < ApplicationController
  PER_PAGE_DEFAULT = 10
  PER_PAGE_MAX = 50
  SORTS = { "newest" => :newest_first, "oldest" => :oldest_first }.freeze

  before_action :require_login, only: %i[new create edit update destroy]
  before_action :set_item, only: %i[show edit update destroy]
  before_action :authorize_item_owner!, only: %i[edit update destroy]

  def index
    @categories = Item.distinct.order(:category).pluck(:category)
    @kind = params[:kind] if Item::KINDS.include?(params[:kind])
    @status = params[:status] if Item::STATUSES.include?(params[:status])
    @category = params[:category] if @categories.include?(params[:category])
    @sort = SORTS.key?(params[:sort]) ? params[:sort] : "newest"
    @query = params[:q].is_a?(String) ? params[:q].strip : ""

    items = Item.includes(:user, :claims).public_send(SORTS[@sort])
    if @query.present?
      pattern = "%#{ActiveRecord::Base.sanitize_sql_like(@query, "!")}%"
      items = items.where(
        "title LIKE :q ESCAPE '!' OR description LIKE :q ESCAPE '!' " \
        "OR category LIKE :q ESCAPE '!' OR location LIKE :q ESCAPE '!'",
        q: pattern
      )
    end
    items = items.where(kind: @kind) if @kind
    items = items.where(status: @status) if @status
    items = items.where(category: @category) if @category

    @items = items.page(page_number).per(per_page)
    @open_items_count = Item.where(status: "open").count
    @items_count = Item.count
  end

  def show
  end

  def new
    @item = current_user.items.new(kind: "lost", status: "open", occurred_on: Date.current)
  end

  def create
    @item = current_user.items.new(item_create_params)

    if @item.save
      redirect_to @item, notice: "Item was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @item.update(item_update_params)
      redirect_to @item, notice: "Item was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @item.destroy!
    redirect_to items_path, notice: "Item was successfully deleted."
  end

  private

  def set_item
    @item = Item.includes(:user, claims: :claimant).find(params[:id])
  end

  def authorize_item_owner!
    return if current_user.id == @item.user_id || current_user.staff?

    render_forbidden
  end

  def item_create_params
    params.require(:item).permit(:title, :description, :kind, :category, :location, :occurred_on)
  end

  def item_update_params
    params.require(:item).permit(:title, :description, :kind, :category, :location, :occurred_on, :status)
  end

  def page_number
    raw = params[:page]
    (raw.is_a?(String) ? raw.to_i : 1).clamp(1, 10_000)
  end

  def per_page
    raw = params[:per_page]
    requested = raw.is_a?(String) ? raw.to_i : 0
    requested = PER_PAGE_DEFAULT if requested <= 0
    [ requested, PER_PAGE_MAX ].min
  end
end
