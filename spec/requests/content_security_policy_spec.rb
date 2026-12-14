# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Content Security Policy" do
  def csp_nonce
    response.parsed_body.at("meta[name=csp-nonce]")["content"]
  end

  it "only allows scripts from the application, with the nonce printed in the page" do
    sign_in

    get "/"

    expect(response.headers["Content-Security-Policy"])
      .to include("script-src 'self' 'nonce-#{csp_nonce}';")
  end

  it "generates a nonce on each request, unrelated to the session cookie" do
    sign_in

    get "/"
    first_nonce = csp_nonce

    get "/"
    second_nonce = csp_nonce

    expect(second_nonce).not_to eq(first_nonce)
    expect(second_nonce).not_to eq(cookies["_passerelle_session"])
  end
end
