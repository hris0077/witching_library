module Graph
  class Interrupt < StandardError
    attr_reader :payload

    def initialize(payload:)
      @payload = payload
      super("Workflow interrupted")
    end
  end
end
