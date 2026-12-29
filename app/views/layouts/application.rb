# frozen_string_literal: true

module Views
  module Layouts
    class Application < Components::Base
      include Phlex::Rails::Helpers::CSRFMetaTags
      include Phlex::Rails::Helpers::CSPMetaTag
      include Phlex::Rails::Helpers::StylesheetLinkTag
      include Phlex::Rails::Helpers::JavascriptIncludeTag
      include Phlex::Rails::Helpers::LinkTo
      include Phlex::Rails::Helpers::LinkToUnlessCurrent
      include Phlex::Rails::Helpers::Flash

      def view_template
        doctype

        html do
          head do
            title { "YourAppNameHere" }
            csrf_meta_tags
            csp_meta_tag
            pwa_tags

            stylesheet_link_tag("application", media: "all")
            javascript_include_tag("application")
          end

          action = "keydown@document->hotkeys#handleKeydown"
          body(data: { controller: "hotkeys", action: }) do
            if current_user.logged_in?
              plain(current_user.email)
              link_to("Account", account_path)
              button_to("Log Out", session_path, method: :delete)
            else
              link_to_unless_current("Log In", new_session_path)
              link_to_unless_current("Sign Up", new_account_path)
            end

            div(class: "flashes") do
              flash.each do |type, message|
                div(class: "flash-#{type}") { message }
              end
            end

            yield
          end
        end
      end

      private

      def pwa_tags
        link(rel: "manifest", href: pwa_manifest_path)
        return unless Rails.configuration.x.service_worker

        service_worker_tag
        push_sync_tag
      end

      def service_worker_tag
        return unless current_user.logged_in?

        path = pwa_service_worker_path(format: :js)
        meta(name: "service-worker", content: path)
      end

      # Tells app/javascript/pwa/push_sync.ts who's logged in, so it can let
      # the server know when that changes on this browser.
      def push_sync_tag
        return unless PushSubscription.enabled?

        user = current_user.logged_in? ? current_user.id : ""
        meta(
          name: "push-sync",
          content: sync_push_subscription_path,
          data: { user: },
        )
      end
    end
  end
end
