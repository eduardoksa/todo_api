require 'rails_helper'

RSpec.describe "Api::V1::Todos", type: :request do
  def json_response
    JSON.parse(response.body)
  end

  describe "GET /api/v1/todos" do
    context "with pagination" do
      before do
        create_list(:todo, 50)
      end

      it "returns first page with 20 items by default" do
        get "/api/v1/todos"

        expect(response).to have_http_status(:ok)
        expect(json_response["data"].size).to eq(20)
        expect(json_response["pagination"]["current_page"]).to eq(1)
        expect(json_response["pagination"]["total_pages"]).to eq(3)
        expect(json_response["pagination"]["total_count"]).to eq(50)
        expect(json_response["pagination"]["per_page"]).to eq(20)
      end

      it "returns second page when page=2" do
        get "/api/v1/todos", params: { page: 2 }

        expect(response).to have_http_status(:ok)
        expect(json_response["data"].size).to eq(20)
        expect(json_response["pagination"]["current_page"]).to eq(2)
        expect(json_response["pagination"]["prev_page"]).to eq(1)
        expect(json_response["pagination"]["next_page"]).to eq(3)
      end

      it "returns last page with remaining items" do
        get "/api/v1/todos", params: { page: 3 }

        expect(response).to have_http_status(:ok)
        expect(json_response["data"].size).to eq(10)
        expect(json_response["pagination"]["current_page"]).to eq(3)
        expect(json_response["pagination"]["next_page"]).to be_nil
      end

      it "respects custom per_page parameter" do
        get "/api/v1/todos", params: { per_page: 10 }

        expect(response).to have_http_status(:ok)
        expect(json_response["data"].size).to eq(10)
        expect(json_response["pagination"]["total_pages"]).to eq(5)
        expect(json_response["pagination"]["per_page"]).to eq(10)
      end

      it "limits per_page to maximum of 100" do
        get "/api/v1/todos", params: { per_page: 200 }

        expect(response).to have_http_status(:ok)
        expect(json_response["pagination"]["per_page"]).to eq(100)
      end

      it "returns empty array for page beyond total" do
        get "/api/v1/todos", params: { page: 999 }

        expect(response).to have_http_status(:ok)
        expect(json_response["data"]).to be_empty
      end
    end

    context "without todos" do
      it "returns empty data with pagination info" do
        get "/api/v1/todos"

        expect(response).to have_http_status(:ok)
        expect(json_response["data"]).to eq([])
        expect(json_response["pagination"]["total_count"]).to eq(0)
        expect(json_response["pagination"]["total_pages"]).to eq(0)
      end
    end
  end
end
