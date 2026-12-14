# frozen_string_literal: true

require "rails_helper"

RSpec.describe "PasswordsController#strengh_test" do
  subject(:request) do
    post "/password/strength_test", as:, headers:, params:, xhr:
  end

  let(:as)      { |e| e.metadata[:as] }
  let(:headers) { |e| e.metadata[:headers] }
  let(:params)  { |e| e.metadata.fetch(:params, { password: "azerty" }) }
  let(:xhr)     { |e| e.metadata[:xhr] }

  describe "responses" do
    context "when requesting HTML" do
      it { expect(response).to have_http_status(:not_acceptable) }
      it { expect(response).to have_media_type(:html) }
      it { expect(response).to have_html_body }
    end

    context "when requesting turbo frame", :xhr, headers: { "Turbo-Frame" => "content" } do
      context "when the password is present" do
        it { expect(response).to have_http_status(:success) }
        it { expect(response).to have_media_type(:html) }
        it { expect(response).to have_html_body }
        it { expect(response).to have_html_body.with_turbo_frame("password-strength-test-result") }
      end

      context "when the password has the maximum length", params: { password: "a" * 128 } do
        it { expect(response).to have_http_status(:success) }
        it { expect(response).to have_html_body.with_turbo_frame("password-strength-test-result") }
      end

      context "when the password is longer than the maximum length", params: { password: "a" * 129 } do
        it { expect(response).to have_http_status(:bad_request) }
        it { expect(response).to have_media_type(:html) }
        it { expect(response).to have_html_body }
      end

      context "when the password is empty", params: { password: "" } do
        it { expect(response).to have_http_status(:bad_request) }
        it { expect(response).to have_media_type(:html) }
        it { expect(response).to have_html_body }
      end

      context "when the password is not a string", params: { password: { foo: "bar" } } do
        it { expect(response).to have_http_status(:bad_request) }
        it { expect(response).to have_media_type(:html) }
        it { expect(response).to have_html_body }
      end
    end
  end

  describe "throttling" do
    around do |example|
      store = Rack::Attack.cache.store
      Rack::Attack.cache.store = ActiveSupport::Cache::MemoryStore.new
      example.run
    ensure
      Rack::Attack.cache.store = store
    end

    it "rejects requests from the same IP above 20 requests in 20 seconds" do
      headers = { "Turbo-Frame" => "content" }
      params  = { password: "azerty" }

      Timecop.freeze do
        20.times { post("/password/strength_test", headers:, params:, xhr: true) }
        expect(response).to have_http_status(:success)

        post("/password/strength_test", headers:, params:, xhr: true)
        expect(response).to have_http_status(:too_many_requests)
      end
    end
  end
end
