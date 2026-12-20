class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  helper_method :current_user, :logged_in?

  rescue_from ActiveRecord::RecordNotFound, with: :render_not_found

  private

  def current_user
    return @current_user if defined?(@current_user)

    @current_user = session[:user_id] && User.find_by(id: session[:user_id])
  end

  def logged_in?
    current_user.present?
  end

  def require_login
    return if logged_in?

    session[:return_to] = request.fullpath if request.get? || request.head?
    redirect_to login_path, alert: "Please log in to continue."
  end

  def render_forbidden
    render template: "shared/forbidden", status: :forbidden
  end

  def render_not_found
    if request.format.html?
      render file: Rails.public_path.join("404.html"), status: :not_found, layout: false
    else
      head :not_found
    end
  end
end
