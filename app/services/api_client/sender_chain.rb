# frozen_string_literal: true

module ApiClient
  class SenderChain
    # @param chain [Array<#call>] outermost first; the last one sends the HTTP request
    def initialize(chain)
      *middlewares, sender = chain

      @pipeline = middlewares.reverse.reduce(sender.method(:call)) do |inner, middleware|
        ->(data) { middleware.call(data, &inner) }
      end
    end

    # @param data [RequestData]
    # @return [ApiResult]
    def call(data) = @pipeline.call(data) # rubocop:disable Rails/Delegate
  end
end
