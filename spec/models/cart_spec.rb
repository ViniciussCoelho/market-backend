require 'rails_helper'

RSpec.describe Cart, type: :model do
  context 'when validating' do
    it 'validates numericality of total_price' do
      cart = described_class.new(total_price: -1)
      expect(cart.valid?).to be_falsey
      expect(cart.errors[:total_price]).to include("must be greater than or equal to 0")
    end
  end

  describe 'scope and abandon cart' do
    let(:shopping_cart) { Cart.create!(status: :active, last_interaction_at: Time.current) }

    it 'marks the shopping cart as abandoned if inactive for a certain time' do
      shopping_cart.update!(last_interaction_at: 4.hours.ago)

      expect {
        Carts::CleanupService.call
        shopping_cart.reload
      }.to change { shopping_cart.abandoned? }.from(false).to(true)
    end
  end

  describe 'remove_if_abandoned' do
    let(:shopping_cart) { Cart.create!(status: :abandoned, last_interaction_at: 8.days.ago) }

    it 'removes the shopping cart if abandoned for a certain time' do
      shopping_cart

      expect {
        Carts::CleanupService.call
      }.to change { Cart.count }.by(-1)
    end
  end
end
