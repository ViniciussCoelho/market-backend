module Carts
  class AddItemService < ApplicationService
    def initialize(cart, product_id, quantity)
      @cart = cart
      @product_id = product_id
      @quantity = quantity.to_i
    end

    def call
      cart_item = @cart.cart_items.find_by(product_id: @product_id)

      if cart_item
        cart_item.quantity += @quantity
        cart_item.save!
      else
        @cart.cart_items.create!(product_id: @product_id, quantity: @quantity)
      end

      @cart.update_interaction_and_total!
      @cart
    end
  end
end
