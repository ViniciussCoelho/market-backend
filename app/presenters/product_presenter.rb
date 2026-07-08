class ProductPresenter
  def initialize(product)
    @product = product
  end

  def as_json(*)
    {
      id: @product.id,
      name: @product.name,
      price: @product.price.to_f
    }
  end

  def self.collection(products)
    products.map { |product| new(product).as_json }
  end
end
