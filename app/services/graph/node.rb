module Graph
  class Node
    def initialize(name:)
      @name = name
    end

    def call(state, resume = nil)
      raise NotImplementedError
    end
  end
end
