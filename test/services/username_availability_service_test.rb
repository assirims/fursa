# frozen_string_literal: true

require "test_helper"

class UsernameAvailabilityServiceTest < ActiveSupport::TestCase
  setup do
    @existing_user = User.create!(
      username: "takenuser",
      email: "taken@example.com",
      password: "password123",
      password_confirmation: "password123"
    )
  end

  test "available? returns false for existing username" do
    assert_not UsernameAvailabilityService.available?("takenuser")
    assert_not UsernameAvailabilityService.available?("TAKENUSER")
  end

  test "available? returns true for new username" do
    assert UsernameAvailabilityService.available?("newuser")
    assert UsernameAvailabilityService.available?("unique_name_123")
  end

  test "available? returns false for blank username" do
    assert_not UsernameAvailabilityService.available?("")
    assert_not UsernameAvailabilityService.available?(nil)
  end

  test "normalize strips and downcases" do
    assert_equal "johndoe", UsernameAvailabilityService.normalize("  JohnDoe  ")
  end
end
