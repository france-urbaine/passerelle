# frozen_string_literal: true

require "rails_helper"

RSpec.describe UI::Noscript::Component do
  it "wraps content in a noscript tag removed by a Stimulus controller" do
    render_inline described_class.new do
      tag.p "Hello World"
    end

    expect(page).to have_selector("noscript") do |noscript|
      expect(noscript).to have_html_attribute("id").to match(/^noscript-.{6}$/)
      expect(noscript).to have_html_attribute("data-controller").with_value("noscript")
      expect(noscript).to have_selector("p", text: "Hello World")
    end
  end

  it "doesn't render any inline script" do
    render_inline described_class.new do
      tag.p "Hello World"
    end

    expect(page).to have_no_selector("script", visible: :all)
  end

  it "accepts a custom ID" do
    render_inline described_class.new(id: "backup-content") do
      tag.p "Hello World"
    end

    expect(page).to have_selector("noscript") do |noscript|
      expect(noscript).to have_html_attribute("id").with_value("backup-content")
    end
  end
end
