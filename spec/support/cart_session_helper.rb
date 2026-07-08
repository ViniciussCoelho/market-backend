module CartSessionHelper
  def stub_cart_session(cart)
    allow_any_instance_of(ApplicationController).to receive(:current_cart).and_return(cart)
  end
end

RSpec.configure do |config|
  config.include CartSessionHelper, type: :request
end
