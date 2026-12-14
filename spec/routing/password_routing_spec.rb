# frozen_string_literal: true

require "rails_helper"

RSpec.describe PasswordsController do
  it { expect(post: "/password/strength_test").to route_to("passwords#strength_test") }
  it { expect(get: "/password/strength_test").not_to be_routable }
end
