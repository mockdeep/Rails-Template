# frozen_string_literal: true

class User < ApplicationRecord
  EMAIL_REGEXP = URI::MailTo::EMAIL_REGEXP.freeze

  has_secure_password

  has_many(:push_subscriptions, dependent: :delete_all)

  normalizes :email, with: ->(email) { email.to_s.strip.downcase }

  validates :email, presence: true, format: EMAIL_REGEXP, uniqueness: true

  def self.find_by(args)
    super || NullUser.new
  end

  def self.find(id)
    id ? super : NullUser.new
  end

  def logged_in?
    true
  end

  def admin?
    false
  end

  # Sends a push notification to each device the user turned notifications on
  # for and is still logged in on. `path` is the page to open when the
  # notification is clicked.
  def notify(title:, body:, path:)
    push_subscriptions.active.each do |subscription|
      PushNotificationJob.perform_later(subscription, title:, body:, path:)
    end
  end
end
