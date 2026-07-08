class MarkCartAsAbandonedJob
  include Sidekiq::Job

  def perform
    Carts::CleanupService.call
  end
end
