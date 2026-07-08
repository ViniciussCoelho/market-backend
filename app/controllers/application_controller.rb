class ApplicationController < ActionController::API
  include ActionController::Cookies

  rescue_from ActiveRecord::RecordNotFound, with: :not_found

  private

  def current_cart
    @current_cart ||= Cart.find_by(id: session[:cart_id]) || Cart.new(status: :active)
  end

  def save_cart_in_session(cart)
    if cart.new_record?
      cart.last_interaction_at = Time.current
      cart.save!
      session[:cart_id] = cart.id
    end
  end

  def not_found
    render json: { error: 'Not found' }, status: :not_found
  end
end
