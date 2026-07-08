require 'rails_helper'

RSpec.describe Carts::AddItemService do
  let(:cart) { Cart.create!(status: :active, last_interaction_at: Time.current) }
  let(:product) { Product.create!(name: 'Test Product', price: 15.0) }

  describe '#call' do
    context 'when the product is not in the cart' do
      it 'adds the product to the cart' do
        expect {
          described_class.call(cart, product.id, 2)
        }.to change(cart.cart_items, :count).by(1)

        item = cart.cart_items.last
        expect(item.product_id).to eq(product.id)
        expect(item.quantity).to eq(2)
      end

      it 'updates last_interaction_at' do
        expect {
          described_class.call(cart, product.id, 1)
        }.to change { cart.reload.last_interaction_at }
      end
    end

    context 'when the product is already in the cart' do
      let!(:cart_item) { CartItem.create!(cart: cart, product: product, quantity: 2) }

      it 'increments the quantity of the existing item' do
        expect {
          described_class.call(cart, product.id, 3)
        }.not_to change(cart.cart_items, :count)

        expect(cart_item.reload.quantity).to eq(5)
      end
    end
  end
end
