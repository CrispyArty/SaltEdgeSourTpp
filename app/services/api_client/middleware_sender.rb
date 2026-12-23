# frozen_string_literal: true

module ApiClient
  # Decorator that runs middlewares around a sender.
  class MiddlewareSender
    # @param middlewares [Array<#call>] outermost first; each one yields the request data to the next
    # @param sender [#call] sends the HTTP request
    def initialize(middlewares:, sender: ApiClient::Sender.new)
      @pipeline = middlewares.reverse.reduce(sender.method(:call)) do |inner, middleware|
        ->(data) { middleware.call(data, &inner) }
      end
    end

    # @param data [RequestData]
    # @return [ApiResult]
    def call(data) = @pipeline.call(data) # rubocop:disable Rails/Delegate
  end
end
