# frozen_string_literal: true

require "rails_helper"

RSpec.describe AmazingPrintMaskedAttributes do
  it "masks the 2FA secret, password hash and Devise tokens of users" do
    user = build_stubbed(:user, otp_secret: "64MKG4S4GZ6W7MTEWB2EBDPR", reset_password_token: "reset-password-token")

    expect(user.ai(plain: true)).to include(
      'otp_secret: "[FILTERED]"',
      'encrypted_password: "[FILTERED]"',
      'reset_password_token: "[FILTERED]"'
    )
  end

  it "shows nil for masked attributes without a value" do
    user = build_stubbed(:user, locked_at: nil)

    expect(user.ai(plain: true)).to include("locked_at: nil")
  end

  it "masks the 2FA secret of users when it was encrypted with other keys" do
    user       = create(:user)
    other_keys = ActiveRecord::Encryption::DerivedSecretKeyProvider.new("other-primary-key")

    ActiveRecord::Encryption.with_encryption_context(key_provider: other_keys) do
      user.update_columns(otp_secret: User.generate_otp_secret)
    end

    expect(User.find(user.id).ai(plain: true)).to include('otp_secret: "[FILTERED]"')
  end

  it "prints the other attributes of users" do
    user = build_stubbed(:user)

    expect(user.ai(plain: true)).to include(user.id, user.email, user.name)
  end

  it "prints records without masked attributes as is" do
    commune = build_stubbed(:commune)

    expect(commune.ai(plain: true)).not_to include("[FILTERED]")
  end
end
