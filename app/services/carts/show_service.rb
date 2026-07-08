module Carts
  class ShowService < ApplicationService
    def initialize(cart)
      @cart = cart
    end

    def call
      return @cart unless @cart.persisted?

      @cart.cart_items.includes(:product).load
      @cart
    end
  end
end
