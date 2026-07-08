module Products
  class CreateService < ApplicationService
    def initialize(params)
      @params = params
    end

    def call
      product = ::Product.new(@params)
      product.save
      product
    end
  end
end
