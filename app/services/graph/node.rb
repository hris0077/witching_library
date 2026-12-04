module Graph
  class Node
    def initialize(name:)
      @name = name
    end

    def call(state, resume = nil)
      # B: get the child's fields
      # A: print the node's name
      # C: return the new state, with those fields and total_rounds + 1
      fields = updates(state, resume)
      puts "this is the #{@name} node"
      state.with(**fields, total_rounds: state.total_rounds + 1)
    end

    def updates(state, resume)
      raise NotImplementedError
    end
  end
end
