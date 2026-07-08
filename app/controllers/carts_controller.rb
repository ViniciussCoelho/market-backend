class CartsController < ApplicationController
  def show
    cart = current_cart.includes(cart_items: :product)
    render json: CartPresenter.new(cart).as_json, status: :ok
  end
end
