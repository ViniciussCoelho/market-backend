require 'rails_helper'

RSpec.describe MarkCartAsAbandonedJob, type: :job do
  describe '#perform' do
    it 'marks active carts without interaction for more than 3 hours as abandoned' do
      cart = Cart.create!(status: :active, last_interaction_at: 4.hours.ago)

      described_class.new.perform

      expect(cart.reload).to be_abandoned
    end

    it 'does not mark recently interacted active carts as abandoned' do
      cart = Cart.create!(status: :active, last_interaction_at: 2.hours.ago)

      described_class.new.perform

      expect(cart.reload).to be_active
    end

    it 'removes abandoned carts without interaction for more than 7 days' do
      Cart.create!(status: :abandoned, last_interaction_at: 8.days.ago)

      expect {
        described_class.new.perform
      }.to change(Cart, :count).by(-1)
    end

    it 'keeps recently abandoned carts' do
      cart = Cart.create!(status: :abandoned, last_interaction_at: 6.days.ago)

      described_class.new.perform

      expect(Cart.exists?(cart.id)).to be(true)
    end
  end
end
