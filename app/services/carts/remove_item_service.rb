module Carts
  class RemoveItemService < ApplicationService
    def initialize(cart, product_id)
      @cart = cart
      @product_id = product_id
    end

    def call
      cart_item = @cart.cart_items.find_by!(product_id: @product_id)
      cart_item.destroy!

      @cart.update_interaction_and_total!
      @cart
    end
  end
end
