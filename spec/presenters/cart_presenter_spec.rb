require 'rails_helper'

RSpec.describe CartPresenter do
  describe '#as_json' do
    let(:cart) { Cart.create!(status: :active, last_interaction_at: Time.current) }
    let(:product1) { Product.create!(name: 'Produto 1', price: 10.0) }
    let(:product2) { Product.create!(name: 'Produto 2', price: 20.0) }

    before do
      CartItem.create!(cart: cart, product: product1, quantity: 2)
      CartItem.create!(cart: cart, product: product2, quantity: 1)
    end

    it 'formats the cart according to the contract' do
      presenter = CartPresenter.new(cart)
      result = presenter.as_json

      expect(result[:id]).to eq(cart.id)
      expect(result[:total_price]).to eq(40.0)

      expect(result[:products]).to contain_exactly(
        {
          id: product1.id,
          name: 'Produto 1',
          quantity: 2,
          unit_price: 10.0,
          total_price: 20.0
        },
        {
          id: product2.id,
          name: 'Produto 2',
          quantity: 1,
          unit_price: 20.0,
          total_price: 20.0
        }
      )
    end
  end
end
