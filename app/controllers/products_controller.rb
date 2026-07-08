class ProductsController < ApplicationController
  before_action :set_product, only: %i[show update destroy]

  def index
    products = Product.all
    render json: ProductPresenter.collection(products), status: :ok
  end

  def show
    render json: ProductPresenter.new(@product).as_json, status: :ok
  end

  def create
    product = Products::CreateService.call(product_params)

    if product.persisted?
      render json: ProductPresenter.new(product).as_json, status: :created
    else
      render json: { errors: product.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    product = Products::UpdateService.call(@product, product_params)

    if product.errors.empty?
      render json: ProductPresenter.new(product).as_json, status: :ok
    else
      render json: { errors: product.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    Products::DestroyService.call(@product)
    head :no_content
  end

  private

  def set_product
    @product = Product.find(params[:id])
  end

  def product_params
    params.require(:product).permit(:name, :price)
  end
end
