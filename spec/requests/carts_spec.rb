require 'rails_helper'

RSpec.describe "/carts", type: :request do
  describe "GET /cart" do
    it "returns an empty cart if none exists in session" do
      get '/cart', as: :json

      expect(response).to have_http_status(:ok)
      json_response = JSON.parse(response.body)

      expect(json_response['id']).to be_nil
      expect(json_response['products']).to be_empty
      expect(json_response['total_price']).to eq(0.0)
    end

    context "when a cart exists" do
      let(:cart) { Cart.create!(status: :active, last_interaction_at: Time.current) }
      let(:product) { Product.create!(name: "Test Product", price: 10.0) }

      before do
        CartItem.create!(cart: cart, product: product, quantity: 2)

        stub_cart_session(cart)
      end

      it "returns the cart details" do
        get '/cart', as: :json

        expect(response).to have_http_status(:ok)
        json_response = JSON.parse(response.body)

        expect(json_response['id']).to eq(cart.id)
        expect(json_response['products'].first['name']).to eq("Test Product")
        expect(json_response['products'].first['quantity']).to eq(2)
        expect(json_response['total_price']).to eq(20.0)
      end
    end
  end

  describe "POST /cart" do
    let(:product) { Product.create!(name: 'Test', price: 15.0) }

    it "creates a new cart and adds the item" do
      expect {
        post '/cart', params: { product_id: product.id, quantity: 2 }, as: :json
      }.to change(Cart, :count).by(1).and change(CartItem, :count).by(1)

      expect(response).to have_http_status(:created)

      json_response = JSON.parse(response.body)
      expect(json_response['id']).to be_present
      expect(json_response['products'].first['quantity']).to eq(2)
      expect(json_response['total_price']).to eq(30.0)
    end

    it "returns 422 when quantity is invalid" do
      expect {
        post '/cart', params: { product_id: product.id, quantity: -1 }, as: :json
      }.not_to change(CartItem, :count)

      expect(response).to have_http_status(:unprocessable_entity)

      json_response = JSON.parse(response.body)
      expect(json_response['errors']).to include('Quantity must be greater than 0')
    end
  end

  describe "POST /cart/add_item" do
    let(:cart) { Cart.create!(status: :active, last_interaction_at: Time.current) }
    let(:product) { Product.create!(name: "Test Product", price: 10.0) }
    let!(:cart_item) { CartItem.create!(cart: cart, product: product, quantity: 1) }

    before do
      stub_cart_session(cart)
    end

    context 'when the product already is in the cart' do
      subject do
        post '/cart/add_item', params: { product_id: product.id, quantity: 1 }, as: :json
        post '/cart/add_item', params: { product_id: product.id, quantity: 1 }, as: :json
      end

      it 'updates the quantity of the existing item in the cart' do
        expect { subject }.to change { cart_item.reload.quantity }.by(2)
      end

      it 'returns 422 when the quantity update would make the item invalid' do
        post '/cart/add_item', params: { product_id: product.id, quantity: -2 }, as: :json

        expect(response).to have_http_status(:unprocessable_entity)

        json_response = JSON.parse(response.body)
        expect(json_response['errors']).to include('Quantity must be greater than 0')
      end
    end
  end

  describe "DELETE /cart/:product_id" do
    let(:cart) { Cart.create!(status: :active, last_interaction_at: Time.current) }
    let(:product) { Product.create!(name: 'Test', price: 10.0) }

    before do
      CartItem.create!(cart: cart, product: product, quantity: 1)
      stub_cart_session(cart)
    end

    it "removes the item from the cart" do
      expect {
        delete "/cart/#{product.id}", as: :json
      }.to change(CartItem, :count).by(-1)

      expect(response).to have_http_status(:ok)

      json_response = JSON.parse(response.body)
      expect(json_response['products']).to be_empty
      expect(json_response['total_price']).to eq(0.0)
    end

    it "returns 404 if the product is not in the cart" do
      delete "/cart/9999", as: :json
      expect(response).to have_http_status(:not_found)
    end
  end
end
