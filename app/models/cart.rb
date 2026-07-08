class Cart < ApplicationRecord
  has_many :cart_items, dependent: :destroy
  has_many :products, through: :cart_items

  enum status: { active: 0, abandoned: 1 }

  validates_numericality_of :total_price, greater_than_or_equal_to: 0

  def update_interaction_and_total!
    new_total = cart_items.includes(:product).sum { |item| item.quantity * item.product.price }
    update!(
      last_interaction_at: Time.current,
      total_price: new_total
    )
  end
end
