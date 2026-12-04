module Graph
  class Retriever < Node
    def call(state, resume = nil)
      puts "this is the #{@name} node"
      values = { documents: [ "Lord Of the rings" ], total_rounds: state.total_rounds + 1 }
      state.with(**values)
    end
  end
end
