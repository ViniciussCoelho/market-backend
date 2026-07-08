module Carts
  class ChangeQuantityService < ApplicationService
    def initialize(cart, product_id, quantity)
      @cart = cart
      @product_id = product_id
      @quantity = quantity.to_i
    end

    def call
      cart_item = @cart.cart_items.find_by!(product_id: @product_id)

      if @quantity <= 0
        cart_item.destroy!
      else
        cart_item.update!(quantity: @quantity)
      end

      @cart.update_interaction_and_total!
      @cart
    end
  end
end
