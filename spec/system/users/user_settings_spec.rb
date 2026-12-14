# frozen_string_literal: true

require "system_helper"

RSpec.describe "User settings" do
  fixtures :all

  before { sign_in(users(:marc)) }

  it "checks the strength of a new password while typing it" do
    visit "/compte/parametres"

    expect(page).to have_selector("h1", text: "Paramètres")

    # Type a weak password
    #
    fill_in "Nouveau mot de passe (12 caractères minimum)", with: "azertyazerty"

    expect(page).to have_selector("#password-strength-test-result", text: "Sécurité du mot de passe : Très faible")

    # Replace it by a strong password
    #
    fill_in "Nouveau mot de passe (12 caractères minimum)", with: "czdeTobV-Bub_yZ4Q7B8"

    expect(page).to have_selector("#password-strength-test-result", text: "Sécurité du mot de passe : Très bonne")

    # Clear the password
    #
    fill_in "Nouveau mot de passe (12 caractères minimum)", with: ""

    expect(page).to have_no_selector("#password-strength-test-result", text: "Sécurité du mot de passe")
  end
end
