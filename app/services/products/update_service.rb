module Products
  class UpdateService < ApplicationService
    def initialize(product, params)
      @product = product
      @params = params
    end

    def call
      @product.update(@params)
      @product
    end
  end
end
