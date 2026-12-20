class ClaimsController < ApplicationController
  PER_PAGE_DEFAULT = 10
  PER_PAGE_MAX = 50
  SORTS = { "newest" => :newest_first, "oldest" => :oldest_first }.freeze

  before_action :require_login
  before_action :set_claim, only: %i[show edit update destroy]
  before_action :authorize_claim_edit!, only: %i[edit update]
  before_action :authorize_claim_destroy!, only: %i[destroy]

  def index
    @items = Item.order(:title)
    @status = params[:status] if Claim::STATUSES.include?(params[:status])
    @item_id = params[:item_id] if params[:item_id].to_s.match?(/\A\d+\z/)
    @sort = SORTS.key?(params[:sort]) ? params[:sort] : "newest"

    claims = Claim.includes(:claimant, item: :user).public_send(SORTS[@sort])
    claims = claims.where(status: @status) if @status
    claims = claims.where(item_id: @item_id) if @item_id

    @claims = claims.page(page_number).per(per_page)
  end

  def show
  end

  def new
    @claim = current_user.claims.new(item_id: params[:item_id])
    @items = Item.order(:title)
  end

  def create
    @claim = current_user.claims.new(claim_create_params)

    if @claim.save
      redirect_to @claim, notice: "Claim was successfully submitted."
    else
      @items = Item.order(:title)
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    attributes = claim_update_params
    if attributes.empty?
      @claim.errors.add(:base, "No permitted changes were submitted.")
      render :edit, status: :unprocessable_entity
    elsif @claim.update(attributes)
      if params[:stream] == "claim_row"
        respond_to do |format|
          format.turbo_stream do
            render turbo_stream: [
              turbo_stream.replace("claim_#{@claim.id}", partial: "claims/row", locals: { claim: @claim }),
              turbo_stream.update("flash", partial: "shared/flash", locals: { notice: "Claim was successfully updated." })
            ]
          end
          format.html { redirect_to @claim, notice: "Claim was successfully updated." }
        end
      else
        redirect_to @claim, notice: "Claim was successfully updated."
      end
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @claim.destroy!
    redirect_to claims_path, notice: "Claim was successfully withdrawn."
  end

  private

  def set_claim
    @claim = Claim.includes(:claimant, item: :user).find(params[:id])
  end

  def authorize_claim_edit!
    return if current_user.id == @claim.claimant_id ||
              current_user.id == @claim.item.user_id ||
              current_user.staff?

    render_forbidden
  end

  def authorize_claim_destroy!
    return if current_user.id == @claim.claimant_id || current_user.staff?

    render_forbidden
  end

  def claim_create_params
    params.require(:claim).permit(:item_id, :message)
  end

  def claim_update_params
    permitted = []
    permitted << :message if current_user.id == @claim.claimant_id
    permitted << :status if current_user.id == @claim.item.user_id || current_user.staff?
    params.require(:claim).permit(*permitted)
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
