class CartPresenter
  def initialize(cart)
    @cart = cart
  end

  def as_json(*)
    products = format_products

    {
      id: @cart.id,
      products: products,
      total_price: products.sum { |product| product[:total_price] }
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
