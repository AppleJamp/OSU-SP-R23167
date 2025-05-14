class ApplicationController < ActionController::Base
  include Pundit::Authorization
  include Pagy::Backend # Přidáno pro Pagy
  protect_from_forgery with: :exception # Doporučeno Devise, pokud tam není

  before_action :configure_permitted_parameters, if: :devise_controller? # Přidáno

  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  protected # Metody pro Devise by měly být protected nebo private

  # Přidáno pro povolení dalších atributů pro Devise
  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:name, :terms_accepted]) # Povolí :name a :terms_accepted při registraci
    devise_parameter_sanitizer.permit(:account_update, keys: [:name]) # Povolí :name při úpravě účtu
  end

  private

  def user_not_authorized
    flash[:alert] = "You are not authorized to perform this action."
    redirect_to(request.referrer || root_path)
  end
end