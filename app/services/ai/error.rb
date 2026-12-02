module Ai
  class Error < StandardError
    class TransientError < Error; end
    class ProviderError < Error; end
  end
end
