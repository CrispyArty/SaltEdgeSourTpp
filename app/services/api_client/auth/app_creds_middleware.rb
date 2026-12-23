# frozen_string_literal: true

module ApiClient
  module Auth
    class AppCredsMiddleware
      def initialize(app_id:, app_secret:)
        @app_id = app_id
        @app_secret = app_secret
      end

      def call(data)
        yield(data.with(headers: data.headers.merge(
          "App-Id" => @app_id,
          "App-Secret" => @app_secret
        )))
      end
    end
  end
end
