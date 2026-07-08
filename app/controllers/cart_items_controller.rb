class CartItemsController < ApplicationController
  def create
    cart = current_cart
    
    save_cart_in_session(cart)
    
    Carts::AddItemService.call(cart, cart_item_params[:product_id], cart_item_params[:quantity])

    render json: CartPresenter.new(cart.reload).as_json, status: :created
  end

  def update
    cart = current_cart

    Carts::ChangeQuantityService.call(cart, cart_item_params[:product_id], cart_item_params[:quantity])

    render json: CartPresenter.new(cart.reload).as_json, status: :ok
  end

  def destroy
    cart = current_cart
    Carts::RemoveItemService.call(cart, params[:product_id])

    render json: CartPresenter.new(cart.reload).as_json, status: :ok
  end

  private

  def cart_item_params
    params.permit(:product_id, :quantity)
  end
end
