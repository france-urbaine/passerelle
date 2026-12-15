# frozen_string_literal: true

class PasswordsController < ApplicationController
  skip_before_action :authenticate_user!
  skip_after_action :verify_authorized

  def strength_test
    return not_acceptable unless turbo_frame_request?

    # zxcvbn is superlinear: an unbounded password can tie up a server thread
    # for several seconds. Longer passwords are rejected by User validations anyway.
    return bad_request if password_params.length > Devise.password_length.max

    result = Zxcvbn.zxcvbn(password_params)

    @score       = result["score"]
    @warning     = result.dig("feedback", "warning").presence&.parameterize&.underscore
    @suggestions = result.dig("feedback", "suggestions").map do |suggestion|
      suggestion.parameterize.underscore
    end
  end

  private

  def password_params
    params.expect(:password)
  end
end
