class CartsController < ApplicationController
  def show
    cart = current_cart
    preloaded_cart = Carts::ShowService.call(cart)

    render json: CartPresenter.new(preloaded_cart).as_json, status: :ok
  end

  def add_item
    cart = current_cart
    save_cart_in_session(cart)

    Carts::AddItemService.call(cart, cart_params[:product_id], cart_params[:quantity])

    render json: CartPresenter.new(cart.reload).as_json, status: :ok
  end

  private

  def cart_params
    params.permit(:product_id, :quantity)
  end
end
