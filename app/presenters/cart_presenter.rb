class CartPresenter
  def initialize(cart)
    @cart = cart
  end

  def as_json(*)
    {
      id: @cart.id,
      products: format_products,
      total_price: @cart.total_price.to_f
    }
  end

  private

  def format_products
    @cart.cart_items.map do |item|
      {
        id: item.product.id,
        name: item.product.name,
        quantity: item.quantity,
        unit_price: item.product.price.to_f,
        total_price: (item.quantity * item.product.price).to_f
      }
    end
  end
end
