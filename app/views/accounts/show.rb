# frozen_string_literal: true

module Views
  module Accounts
    class Show < Views::Base
      attr_accessor :user

      def initialize(user:)
        super()
        self.user = user
      end

      def view_template
        h1 { "My Account" }

        form_with(model: user, url: account_path) do |form|
          render(Components::ErrorExplanation.new(errors: user.errors))

          div(class: "field") do
            form.label(:email)
            form.email_field(:email, required: true)
          end

          div(class: "actions") do
            form.submit("Update Account")
          end
        end

        push_notification_toggle
        a(href: remove_account_path) { "Delete Account" }
      end

      private

      def push_notification_toggle
        return unless PushSubscription.enabled?

        render(Components::PushNotificationToggle.new)
      end
    end
  end
end
