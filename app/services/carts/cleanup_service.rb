module Carts
  class CleanupService < ApplicationService
    def call
      ::Cart.active.where('last_interaction_at <= ?', 3.hours.ago).update_all(status: :abandoned)
      ::Cart.abandoned.where('last_interaction_at <= ?', 7.days.ago).destroy_all
    end
  end
end
